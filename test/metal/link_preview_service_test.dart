// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Characterization tests for link previews
// (lib/services/link_preview_service.dart). Row ids refer to
// docs/testing/metal-test-map.md.
//
// Every request is answered by a MockClient: the generic path would otherwise
// call third-party CORS proxies. The service logs warnings on the failure
// paths; that output is expected.

import 'package:fluffychat/metal/services/link_preview_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late List<http.Request> requests;

  Future<LinkPreviewData?> preview(
    String url,
    http.Response Function(http.Request request) handler,
  ) => http.runWithClient(
    () => LinkPreviewService.getPreview(url),
    () => MockClient((request) async {
      requests.add(request);
      return handler(request);
    }),
  );

  List<String> asked() =>
      requests.map((r) => '${r.method} ${r.url}').toList(growable: false);

  setUp(() => requests = []);

  group('YouTube', () {
    const video = 'https://www.youtube.com/watch?v=abcdefghijk';
    const oembed =
        'https://www.youtube.com/oembed'
        '?url=https%3A%2F%2Fwww.youtube.com%2Fwatch%3Fv%3Dabcdefghijk'
        '&format=json';

    test('CHAT-23 uses oEmbed for title and author, and the best '
        'thumbnail', () async {
      final data = await preview(video, (request) {
        if (request.url.host == 'www.youtube.com') {
          return http.Response(
            '{"title":"An invented talk","author_name":"Example Channel"}',
            200,
          );
        }
        return http.Response('', 200);
      });

      expect(asked(), [
        'GET $oembed',
        'HEAD https://img.youtube.com/vi/abcdefghijk/maxresdefault.jpg',
      ]);
      expect(data!.link, video);
      expect(data.title, 'An invented talk');
      expect(data.description, 'by Example Channel on YouTube');
      expect(
        data.image!.url,
        'https://img.youtube.com/vi/abcdefghijk/maxresdefault.jpg',
      );
      expect(data.image!.width, 1280);
      expect(data.image!.height, 720);
    });

    test('CHAT-23 falls down the thumbnail sizes until one exists', () async {
      final data = await preview('https://youtu.be/abcdefghijk', (request) {
        if (request.method == 'HEAD') {
          return http.Response(
            '',
            request.url.path.endsWith('mqdefault.jpg') ? 200 : 404,
          );
        }
        return http.Response('{"title":"T","author_name":"A"}', 200);
      });

      expect(requests.where((r) => r.method == 'HEAD').map((r) => r.url.path), [
        '/vi/abcdefghijk/maxresdefault.jpg',
        '/vi/abcdefghijk/hqdefault.jpg',
        '/vi/abcdefghijk/mqdefault.jpg',
      ]);
      expect(
        data!.image!.url,
        'https://img.youtube.com/vi/abcdefghijk/mqdefault.jpg',
      );
    });

    test('CHAT-23 with no thumbnail at all, default.jpg is used '
        'unchecked', () async {
      final data = await preview(video, (request) {
        if (request.method == 'HEAD') return http.Response('', 404);
        return http.Response('{"title":"T","author_name":"A"}', 200);
      });

      expect(
        data!.image!.url,
        'https://img.youtube.com/vi/abcdefghijk/default.jpg',
      );
    });

    test('CHAT-23 oEmbed without title or author uses stand-in text', () async {
      final data = await preview(video, (request) => http.Response('{}', 200));

      expect(data!.title, 'YouTube Video');
      expect(data.description, 'by Unknown on YouTube');
    });

    test('CHAT-23 when oEmbed fails, a stand-in card is shown, not '
        'null', () async {
      final data = await preview(video, (request) {
        if (request.method == 'HEAD') return http.Response('', 200);
        return http.Response('gone', 404);
      });

      expect(data!.link, video);
      expect(data.title, 'YouTube Video');
      expect(data.description, 'Watch on YouTube');
      expect(
        data.image!.url,
        'https://img.youtube.com/vi/abcdefghijk/maxresdefault.jpg',
      );
    });

    test('CHAT-23 a YouTube URL with no video id gives null and asks '
        'nothing', () async {
      final data = await preview(
        'https://www.youtube.com/feed/library',
        (request) => http.Response('', 200),
      );

      expect(data, isNull);
      expect(requests, isEmpty);
    });

    test('CHAT-23 shorts and embed URLs are recognised', () async {
      for (final url in [
        'https://www.youtube.com/shorts/abcdefghijk',
        'https://www.youtube.com/embed/abcdefghijk',
      ]) {
        requests = [];
        final data = await preview(url, (request) {
          if (request.method == 'HEAD') return http.Response('', 200);
          return http.Response('{"title":"T","author_name":"A"}', 200);
        });
        expect(
          data!.image!.url,
          'https://img.youtube.com/vi/abcdefghijk/maxresdefault.jpg',
          reason: url,
        );
      }
    });
  });

  group('other sites', () {
    const page = 'https://example.org/articles/first-post';
    const encoded = 'https%3A%2F%2Fexample.org%2Farticles%2Ffirst-post';

    const ogHtml = '''
<html><head>
<title>Plain title</title>
<meta property="og:title" content="An invented article">
<meta property="og:description" content="What the article says.">
<meta property="og:image" content="https://example.org/cover.png">
</head><body></body></html>''';

    test('CHAT-23 reads Open Graph tags through the first proxy', () async {
      final data = await preview(page, (r) => http.Response(ogHtml, 200));

      expect(asked(), ['GET https://api.allorigins.win/raw?url=$encoded']);
      expect(requests.single.headers['User-Agent'], startsWith('Mozilla/5.0'));
      expect(data!.link, page);
      expect(data.title, 'An invented article');
      expect(data.description, 'What the article says.');
      expect(data.image!.url, 'https://example.org/cover.png');
      expect(data.image!.width, 400);
      expect(data.image!.height, 300);
    });

    test('CHAT-23 tries the next proxy when one fails', () async {
      final data = await preview(page, (request) {
        if (request.url.host == 'api.allorigins.win') {
          return http.Response('bad gateway', 502);
        }
        return http.Response(ogHtml, 200);
      });

      expect(asked(), [
        'GET https://api.allorigins.win/raw?url=$encoded',
        'GET https://corsproxy.io/?$encoded',
      ]);
      expect(data!.title, 'An invented article');
    });

    test('CHAT-23 tries the next proxy when one throws', () async {
      final data = await preview(page, (request) {
        if (request.url.host != 'cors-anywhere.herokuapp.com') {
          throw http.ClientException('offline', request.url);
        }
        return http.Response(ogHtml, 200);
      });

      expect(asked(), [
        'GET https://api.allorigins.win/raw?url=$encoded',
        'GET https://corsproxy.io/?$encoded',
        'GET https://cors-anywhere.herokuapp.com/$encoded',
      ]);
      expect(data!.title, 'An invented article');
    });

    test('CHAT-23 falls back to twitter: tags, then <title> and the '
        'description meta tag', () async {
      final twitter = await preview(
        page,
        (r) => http.Response(
          '<meta name="twitter:title" content="Card title">'
          '<meta name="twitter:description" content="Card text">'
          '<meta name="twitter:image" content="https://example.org/card.png">',
          200,
        ),
      );
      expect(twitter!.title, 'Card title');
      expect(twitter.description, 'Card text');
      expect(twitter.image!.url, 'https://example.org/card.png');

      final plain = await preview(
        page,
        (r) => http.Response(
          '<html><head><title>Plain title</title>'
          '<meta name="description" content="Plain text"></head></html>',
          200,
        ),
      );
      expect(plain!.title, 'Plain title');
      expect(plain.description, 'Plain text');
      expect(plain.image, isNull);
    });

    test('CHAT-23 a missing title or description is an empty string', () async {
      final data = await preview(
        page,
        (r) => http.Response(
          '<meta property="og:image" content="https://example.org/i.png">',
          200,
        ),
      );

      expect(data!.title, '');
      expect(data.description, '');
      expect(data.image!.url, 'https://example.org/i.png');
    });

    test('CHAT-23 null when every proxy fails', () async {
      final data = await preview(page, (r) => http.Response('down', 500));

      expect(data, isNull);
      expect(requests.map((r) => r.url.host), [
        'api.allorigins.win',
        'corsproxy.io',
        'cors-anywhere.herokuapp.com',
      ]);
    });

    test('CHAT-23 null when the page has nothing to show', () async {
      final data = await preview(
        page,
        (r) => http.Response('<html><body>hello</body></html>', 200),
      );

      expect(data, isNull);
      // A page with no tags is treated like a failed proxy: all three are
      // asked.
      expect(requests, hasLength(3));
    });
  });

  group('Twitter / X', () {
    const tweet = 'https://x.com/example/status/1';

    test('CHAT-23 uses publish.twitter.com oEmbed, no image', () async {
      final data = await preview(
        tweet,
        (r) => http.Response(
          '{"author_name":"Example Person",'
          '"html":"<blockquote><p>Invented words</p></blockquote>"}',
          200,
        ),
      );

      expect(asked(), [
        ('GET https://publish.twitter.com/oembed'
            '?url=https%3A%2F%2Fx.com%2Fexample%2Fstatus%2F1&omit_script=true'),
      ]);
      expect(data!.link, tweet);
      expect(data.title, 'Tweet by Example Person');
      expect(data.description, 'Invented words');
      expect(data.image, isNull);
    });

    test('CHAT-23 null when oEmbed fails, with no proxy fallback', () async {
      final data = await preview(tweet, (r) => http.Response('nope', 404));

      expect(data, isNull);
      expect(requests, hasLength(1));
    });
  });
}
