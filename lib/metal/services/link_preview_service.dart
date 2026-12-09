// SPDX-FileCopyrightText: 2025-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';

// Simple data classes for link preview
class LinkPreviewData {
  final String link;
  final String? title;
  final String? description;
  final LinkPreviewImage? image;

  LinkPreviewData({
    required this.link,
    this.title,
    this.description,
    this.image,
  });
}

class LinkPreviewImage {
  final String url;
  final double width;
  final double height;

  LinkPreviewImage({
    required this.url,
    required this.width,
    required this.height,
  });
}

class LinkPreviewService {
  // The host app injects the real token at startup; this placeholder makes
  // the Facebook branches fall back to a generic preview.
  static String facebookAccessToken = 'YOUR_FACEBOOK_ACCESS_TOKEN_HERE';
  static final Logger _logger = Logger(
    level: Level.debug,
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
  );

  static Future<LinkPreviewData?> getPreview(String url) async {
    try {
      final uri = Uri.tryParse(url);
      if (uri == null) {
        _logger.w('Invalid URI: $url');
        return null;
      }

      final host = uri.host.toLowerCase();

      // YouTube
      if (host.contains('youtube.com') || host.contains('youtu.be')) {
        return await _getYouTubePreview(url);
      }

      // Instagram
      if (host.contains('instagram.com')) {
        return await _getInstagramPreview(url);
      }

      // Facebook
      if (host.contains('facebook.com')) {
        return await _getFacebookPreview(url);
      }

      // Twitter/X
      if (host.contains('twitter.com') || host.contains('x.com')) {
        return await _getTwitterPreview(url);
      }

      // For other websites, use CORS proxy
      return await _getGenericPreview(url);
    } catch (e, stackTrace) {
      _logger.e('Link preview error', error: e, stackTrace: stackTrace);
      return null;
    }
  }

  static Future<LinkPreviewData?> _getYouTubePreview(String url) async {
    try {
      // Extract video ID from URL
      final videoId = _extractYouTubeVideoId(url);

      if (videoId == null) {
        _logger.w('Could not extract video ID from YouTube URL');
        return null;
      }

      // Use YouTube oEmbed API (no API key required)
      final oembedUrl =
          'https://www.youtube.com/oembed?url=${Uri.encodeComponent(url)}&format=json';

      final response = await http.get(Uri.parse(oembedUrl));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Get the best quality thumbnail
        final thumbnailUrl = await _getBestYouTubeThumbnail(videoId);

        return LinkPreviewData(
          link: url,
          title: '${data['title'] ?? 'YouTube Video'}',
          description: 'by ${data['author_name'] ?? 'Unknown'} on YouTube',
          image: LinkPreviewImage(url: thumbnailUrl, width: 1280, height: 720),
        );
      } else {
        _logger.w('YouTube oEmbed failed: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      _logger.e('YouTube preview error', error: e, stackTrace: stackTrace);
    }

    // Final fallback - create preview with best available thumbnail
    final videoId = _extractYouTubeVideoId(url);
    if (videoId != null) {
      final thumbnailUrl = await _getBestYouTubeThumbnail(videoId);

      return LinkPreviewData(
        link: url,
        title: 'YouTube Video',
        description: 'Watch on YouTube',
        image: LinkPreviewImage(url: thumbnailUrl, width: 1280, height: 720),
      );
    }

    return null;
  }

  static Future<LinkPreviewData?> _getInstagramPreview(String url) async {
    try {
      // Check if API key is set
      if (facebookAccessToken == 'YOUR_FACEBOOK_ACCESS_TOKEN_HERE') {
        _logger.w(
          'Facebook access token not set, falling back to generic preview',
        );
        return await _getGenericPreview(url);
      }

      // Instagram Basic Display API or oEmbed
      // For public posts, we can use oEmbed endpoint
      final oembedUrl =
          'https://graph.facebook.com/v18.0/instagram_oembed'
          '?url=${Uri.encodeComponent(url)}'
          '&access_token=$facebookAccessToken';

      final response = await http.get(Uri.parse(oembedUrl));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        return LinkPreviewData(
          link: url,
          title: data['title'] ?? 'Instagram Post',
          description: data['author_name'] ?? '',
          image: data['thumbnail_url'] != null
              ? LinkPreviewImage(
                  url: data['thumbnail_url'],
                  width: (data['thumbnail_width'] ?? 320).toDouble(),
                  height: (data['thumbnail_height'] ?? 320).toDouble(),
                )
              : null,
        );
      } else {
        _logger.e(
          'Instagram API error: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e, stackTrace) {
      _logger.e('Instagram preview error', error: e, stackTrace: stackTrace);
    }

    // Fallback to generic preview
    _logger.w('Instagram preview failed, trying generic preview');
    return await _getGenericPreview(url);
  }

  static Future<LinkPreviewData?> _getFacebookPreview(String url) async {
    try {
      // Check if API key is set
      if (facebookAccessToken == 'YOUR_FACEBOOK_ACCESS_TOKEN_HERE') {
        _logger.w(
          'Facebook access token not set, falling back to generic preview',
        );
        return await _getGenericPreview(url);
      }

      // Facebook Graph API
      final graphUrl =
          'https://graph.facebook.com/v18.0/'
          '?id=${Uri.encodeComponent(url)}'
          '&fields=og_object{title,description,image}'
          '&access_token=$facebookAccessToken';

      final response = await http.get(Uri.parse(graphUrl));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final ogObject = data['og_object'];

        if (ogObject != null) {
          return LinkPreviewData(
            link: url,
            title: ogObject['title'] ?? 'Facebook Post',
            description: ogObject['description'] ?? '',
            image: ogObject['image'] != null && ogObject['image'].isNotEmpty
                ? LinkPreviewImage(
                    url: ogObject['image'][0]['url'],
                    width: (ogObject['image'][0]['width'] ?? 400).toDouble(),
                    height: (ogObject['image'][0]['height'] ?? 400).toDouble(),
                  )
                : null,
          );
        }
      } else {
        _logger.e(
          'Facebook API error: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e, stackTrace) {
      _logger.e('Facebook preview error', error: e, stackTrace: stackTrace);
    }

    // Fallback to generic preview
    _logger.w('Facebook preview failed, trying generic preview');
    return await _getGenericPreview(url);
  }

  static Future<LinkPreviewData?> _getTwitterPreview(String url) async {
    try {
      // Twitter oEmbed API (no auth required for public tweets)
      final oembedUrl =
          'https://publish.twitter.com/oembed'
          '?url=${Uri.encodeComponent(url)}'
          '&omit_script=true';

      final response = await http.get(Uri.parse(oembedUrl));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        return LinkPreviewData(
          link: url,
          title: 'Tweet by ${data['author_name'] ?? 'Twitter User'}',
          description: _stripHtmlTags(data['html'] ?? ''),
          image: null, // Twitter oEmbed doesn't provide thumbnail images
        );
      } else {
        _logger.e(
          'Twitter API error: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e, stackTrace) {
      _logger.e('Twitter preview error', error: e, stackTrace: stackTrace);
    }
    return null;
  }

  static Future<LinkPreviewData?> _getGenericPreview(String url) async {
    try {
      // Try multiple CORS proxies
      final proxies = [
        'https://api.allorigins.win/raw?url=',
        'https://corsproxy.io/?',
        'https://cors-anywhere.herokuapp.com/',
      ];

      for (final proxy in proxies) {
        try {
          final proxyUrl = '$proxy${Uri.encodeComponent(url)}';

          final response = await http
              .get(
                Uri.parse(proxyUrl),
                headers: {
                  'User-Agent':
                      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
                },
              )
              .timeout(const Duration(seconds: 8));

          if (response.statusCode == 200) {
            final html = response.body;

            // Extract Open Graph tags
            final title =
                _extractMetaContent(html, 'og:title') ??
                _extractMetaContent(html, 'twitter:title') ??
                _extractTitle(html);

            final description =
                _extractMetaContent(html, 'og:description') ??
                _extractMetaContent(html, 'twitter:description') ??
                _extractMetaContent(html, 'description');

            final imageUrl =
                _extractMetaContent(html, 'og:image') ??
                _extractMetaContent(html, 'twitter:image');

            if (title != null || description != null || imageUrl != null) {
              final previewData = LinkPreviewData(
                link: url,
                title: title ?? '',
                description: description ?? '',
                image: imageUrl != null
                    ? LinkPreviewImage(url: imageUrl, width: 400, height: 300)
                    : null,
              );
              return previewData;
            }
          }
        } catch (e) {
          _logger.w('Proxy ${proxy.split('?')[0]} failed: $e');
          continue; // Try next proxy
        }
      }

      _logger.w('All proxies failed for URL: $url');
      return null;
    } catch (e, stackTrace) {
      _logger.e('Generic preview error', error: e, stackTrace: stackTrace);
    }
    return null;
  }

  static Future<String> _getBestYouTubeThumbnail(String videoId) async {
    // Try different thumbnail qualities in order of preference
    final thumbnailOptions = [
      'https://img.youtube.com/vi/$videoId/maxresdefault.jpg',
      'https://img.youtube.com/vi/$videoId/hqdefault.jpg',
      'https://img.youtube.com/vi/$videoId/mqdefault.jpg',
      'https://img.youtube.com/vi/$videoId/default.jpg',
    ];

    for (final thumbnailUrl in thumbnailOptions) {
      try {
        final response = await http.head(Uri.parse(thumbnailUrl));
        if (response.statusCode == 200) {
          return thumbnailUrl;
        }
      } catch (e) {
        // Continue to next option
        continue;
      }
    }

    // Return default as final fallback
    return thumbnailOptions.last;
  }

  static String? _extractYouTubeVideoId(String url) {
    final patterns = [
      RegExp(r'(?:youtube\.com\/watch\?v=|youtu\.be\/)([a-zA-Z0-9_-]{11})'),
      RegExp(r'youtube\.com\/embed\/([a-zA-Z0-9_-]{11})'),
      RegExp(r'youtube\.com\/v\/([a-zA-Z0-9_-]{11})'),
      RegExp(r'youtube\.com\/shorts\/([a-zA-Z0-9_-]{11})'),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(url);
      if (match != null) {
        return match.group(1);
      }
    }
    return null;
  }

  static String? _extractMetaContent(String html, String property) {
    final patterns = [
      RegExp(
        '<meta[^>]*property=["\']$property["\'][^>]*content=["\']([^"\']*)["\']',
        caseSensitive: false,
      ),
      RegExp(
        '<meta[^>]*content=["\']([^"\']*)["\'][^>]*property=["\']$property["\']',
        caseSensitive: false,
      ),
      RegExp(
        '<meta[^>]*name=["\']$property["\'][^>]*content=["\']([^"\']*)["\']',
        caseSensitive: false,
      ),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(html);
      if (match != null) {
        return match.group(1);
      }
    }
    return null;
  }

  static String? _extractTitle(String html) {
    final match = RegExp(
      '<title[^>]*>([^<]*)</title>',
      caseSensitive: false,
    ).firstMatch(html);
    return match?.group(1);
  }

  static String _stripHtmlTags(String html) {
    return html.replaceAll(RegExp(r'<[^>]*>'), '').trim();
  }
}
