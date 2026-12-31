// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:math';

import 'package:fluffychat/config/setting_keys.dart';
import 'package:fluffychat/l10n/l10n.dart';
// METAL: image viewer wrapper and link previews.
import 'package:fluffychat/metal/pages/image_viewer_wrapper.dart';
import 'package:fluffychat/metal/services/link_preview_service.dart';
import 'package:fluffychat/pages/chat/events/poll.dart';
import 'package:fluffychat/pages/chat/events/video_player.dart';
import 'package:fluffychat/widgets/matrix.dart'; // METAL
import 'package:html_unescape/html_unescape.dart'; // METAL
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

import '../../../config/app_config.dart';
import '../../../utils/event_checkbox_extension.dart';
import '../../../utils/platform_infos.dart';
import '../../../utils/url_launcher.dart';
import 'audio_player.dart';
import 'cute_events.dart';
import 'html_message.dart';
import 'image_bubble.dart';
import 'map_bubble.dart';
import 'message_download_content.dart';

// METAL: stateful to hold the link preview cache; upstream fields are read
// through `widget.` below.
class MessageContent extends StatefulWidget {
  final Event event;
  final Color textColor;
  final Color linkColor;
  final void Function(Event)? onInfoTab;
  final BorderRadius borderRadius;
  final Timeline timeline;
  final bool selected;
  final Set<String> bigEmojis;

  const MessageContent(
    this.event, {
    this.onInfoTab,
    super.key,
    required this.timeline,
    required this.textColor,
    required this.linkColor,
    required this.borderRadius,
    required this.selected,
    required this.bigEmojis,
  });

  @override
  State<MessageContent> createState() => _MessageContentState();
}

class _MessageContentState extends State<MessageContent> {
  static final Map<String, dynamic> _previewCache = {};

  // METAL: open METAL's image viewer with Matrix re-provided to the dialog.
  void _onImageTap(BuildContext context) {
    final matrixWidget = Matrix.of(context);
    showDialog(
      context: context,
      builder: (_) => Matrix(
        clients: matrixWidget.widget.clients,
        store: matrixWidget.store,
        // METAL: passive; the app's own Matrix handles the clients.
        listensToClients: false,
        child: ImageViewerWrapper(
          widget.event,
          timeline: widget.timeline,
          outerContext: context,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const fontSize = AppConfig.messageFontSize;
    final buttonTextColor = widget.textColor;
    switch (widget.event.type) {
      case EventTypes.Message:
      case EventTypes.Encrypted:
      case EventTypes.Sticker:
        switch (widget.event.messageType) {
          case MessageTypes.Image:
          case MessageTypes.Sticker:
            if (widget.event.redacted) continue textmessage;
            final maxSize = widget.event.messageType == MessageTypes.Sticker
                ? 128.0
                : 256.0;
            final w = widget.event.content
                .tryGetMap<String, Object?>('info')
                ?.tryGet<int>('w');
            final h = widget.event.content
                .tryGetMap<String, Object?>('info')
                ?.tryGet<int>('h');
            var width = maxSize;
            var height = maxSize;
            var fit = widget.event.messageType == MessageTypes.Sticker
                ? BoxFit.contain
                : BoxFit.cover;
            if (w != null && h != null && w > 0 && h > 0) {
              fit = BoxFit.contain;
              if (w > h) {
                width = maxSize;
                height = max(32, maxSize * (h / w));
              } else {
                height = maxSize;
                width = max(32, maxSize * (w / h));
              }
            }
            return ImageBubble(
              widget.event,
              width: width,
              height: height,
              fit: fit,
              borderRadius: widget.borderRadius,
              timeline: widget.timeline,
              textColor: widget.textColor,
              onTap: () => _onImageTap(context),
            );
          case CuteEventContent.eventType:
            return CuteContent(widget.event);
          case MessageTypes.Audio:
            if (PlatformInfos.isMobile ||
                PlatformInfos.isMacOS ||
                PlatformInfos.isWeb ||
                PlatformInfos.isLinux) {
              return AudioPlayerWidget(
                widget.event,
                color: widget.textColor,
                linkColor: widget.linkColor,
                fontSize: fontSize,
              );
            }
            return MessageDownloadContent(
              widget.event,
              textColor: widget.textColor,
              linkColor: widget.linkColor,
            );
          case MessageTypes.Video:
            return EventVideoPlayer(
              widget.event,
              textColor: widget.textColor,
              linkColor: widget.linkColor,
              timeline: widget.timeline,
            );
          case MessageTypes.File:
            return MessageDownloadContent(
              widget.event,
              textColor: widget.textColor,
              linkColor: widget.linkColor,
            );
          case MessageTypes.Location:
            final geoUri = Uri.tryParse(
              widget.event.content.tryGet<String>('geo_uri')!,
            );
            if (geoUri != null && geoUri.scheme == 'geo') {
              final latlong = geoUri.path
                  .split(';')
                  .first
                  .split(',')
                  .map(double.tryParse)
                  .toList();
              if (latlong.length == 2 &&
                  latlong.first != null &&
                  latlong.last != null) {
                // METAL: map plus an explicit "open in maps" button.
                return Column(
                  mainAxisSize: .min,
                  children: [
                    MapBubble(
                      latitude: latlong.first!,
                      longitude: latlong.last!,
                    ),
                    const SizedBox(height: 6),
                    OutlinedButton.icon(
                      icon: Icon(
                        Icons.location_on_outlined,
                        color: widget.textColor,
                      ),
                      onPressed: UrlLauncher(
                        context,
                        geoUri.toString(),
                      ).launchUrl,
                      label: Text(
                        L10n.of(context).openInMaps,
                        style: TextStyle(color: widget.textColor),
                      ),
                    ),
                  ],
                );
              }
            }
            continue textmessage;
          case MessageTypes.Text:
          case MessageTypes.Notice:
          case MessageTypes.Emote:
          case MessageTypes.None:
          textmessage:
          default:
            if (widget.event.redacted) {
              return RedactionWidget(
                event: widget.event,
                buttonTextColor: buttonTextColor,
                onInfoTab: widget.onInfoTab,
                fontSize: fontSize,
              );
            }
            var html =
                AppSettings.renderHtml.value && widget.event.isRichMessage
                ? widget.event.formattedText
                : widget.event
                      .calcUnlocalizedBody(hideReply: true)
                      .replaceAll('<', '&lt;')
                      .replaceAll('>', '&gt;');
            if (widget.event.messageType == MessageTypes.Emote) {
              html = '* $html';
            }

            final bigEmotes =
                !widget.event.isRichMessage &&
                widget.bigEmojis.contains(widget.event.body);

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // METAL: link preview card above the message text.
                  FutureBuilder<dynamic>(
                    future: _getLinkPreviewData(html),
                    builder: (context, snapshot) {
                      if (snapshot.hasData && snapshot.data != null) {
                        final previewData = snapshot.data;
                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.grey.withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          child: InkWell(
                            onTap: () => UrlLauncher(
                              context,
                              previewData.link,
                            ).launchUrl(),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (previewData.image != null)
                                  Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: Image.network(
                                          previewData.image!.url,
                                          width: 60,
                                          height: 60,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (
                                                context,
                                                error,
                                                stackTrace,
                                              ) => Container(
                                                width: 60,
                                                height: 60,
                                                decoration: BoxDecoration(
                                                  color: Colors.grey.withValues(
                                                    alpha: 0.3,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                ),
                                                child: Icon(
                                                  Icons.link,
                                                  color: Colors.grey[600],
                                                ),
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                if (previewData.image != null)
                                  const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (previewData.title?.isNotEmpty == true)
                                        Text(
                                          _decodeText(previewData.title!),
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      if (previewData.description?.isNotEmpty ==
                                          true)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 4,
                                          ),
                                          child: Text(
                                            _decodeText(
                                              previewData.description!,
                                            ),
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey[600],
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: Row(
                                          children: [
                                            Text(
                                              Uri.parse(previewData.link).host,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: Colors.grey[500],
                                                fontWeight: FontWeight.normal,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                  HtmlMessage(
                    html: html,
                    textColor: widget.textColor,
                    room: widget.event.room,
                    fontSize: AppConfig.messageFontSize * (bigEmotes ? 5 : 1),
                    limitHeight: !widget.selected, // METAL: selected shows all
                    linkStyle: TextStyle(
                      color: widget.linkColor,
                      fontSize: AppConfig.messageFontSize,
                      decoration: TextDecoration.underline,
                      decorationColor: widget.linkColor,
                    ),
                    onOpen: (url) => UrlLauncher(context, url.url).launchUrl(),
                    eventId: widget.event.eventId,
                    checkboxCheckedEvents: widget.event.aggregatedEvents(
                      widget.timeline,
                      EventCheckboxRoomExtension.relationshipType,
                    ),
                  ),
                ],
              ),
            );
        }
      case PollEventContent.startType:
        if (widget.event.redacted) {
          return RedactionWidget(
            event: widget.event,
            buttonTextColor: buttonTextColor,
            onInfoTab: widget.onInfoTab,
            fontSize: fontSize,
          );
        }
        return PollWidget(
          event: widget.event,
          timeline: widget.timeline,
          textColor: widget.textColor,
          linkColor: widget.linkColor,
        );
      case EventTypes.CallInvite:
        return FutureBuilder<User?>(
          future: widget.event.fetchSenderUser(),
          builder: (context, snapshot) {
            return _ButtonContent(
              label: L10n.of(context).startedACall(
                snapshot.data?.calcDisplayname() ??
                    widget.event.senderFromMemoryOrFallback.calcDisplayname(),
              ),
              icon: '📞',
              textColor: buttonTextColor,
              onPressed: () => widget.onInfoTab!(widget.event),
              fontSize: fontSize,
            );
          },
        );
      default:
        return FutureBuilder<User?>(
          future: widget.event.fetchSenderUser(),
          builder: (context, snapshot) {
            return _ButtonContent(
              label: L10n.of(context).userSentUnknownEvent(
                snapshot.data?.calcDisplayname() ??
                    widget.event.senderFromMemoryOrFallback.calcDisplayname(),
                widget.event.type,
              ),
              icon: 'ℹ️',
              textColor: buttonTextColor,
              onPressed: () => widget.onInfoTab!(widget.event),
              fontSize: fontSize,
            );
          },
        );
    }
  }

  // METAL: link preview rules and lookup (to the end of this class).
  /// A list of regular expressions for block rules.
  final _blockRules = [
    RegExp(r'^https?:\/\/metal\.men\/'),
    RegExp(r'metal-men\.zoom\.us\/'),
    RegExp(r':metal\.men'),
  ];

  /// A list of regular expressions for show rules.
  final _showRules = [
    RegExp(r'metal\.men\/events'),
    RegExp(r'(connect|media)\.metal\.men\/'),
    RegExp(r'zoom\.us\/'),
  ];

  /// Determines whether a given URL should be shown or blocked based on a set of rules.
  bool shouldShowPreview(String url) {
    for (final rule in _showRules) {
      if (rule.hasMatch(url)) {
        return true;
      }
    }
    for (final rule in _blockRules) {
      if (rule.hasMatch(url)) {
        return false;
      }
    }
    return true;
  }

  /// Checks if a URL is an email address.
  bool _isEmailAddress(String url) {
    if (url.toLowerCase().startsWith('mailto:')) {
      return true;
    }
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
      caseSensitive: false,
    );
    return emailRegex.hasMatch(url);
  }

  String _decodeText(String text) {
    final unescape = HtmlUnescape();
    return unescape.convert(text);
  }

  Future<dynamic> _getLinkPreviewData(String html) async {
    String? extractedUrl;

    // 1. Try to find a URL within an anchor tag.
    final hrefRegex = RegExp(r'href="([^"]*)"');
    final hrefMatch = hrefRegex.firstMatch(html);

    if (hrefMatch != null) {
      extractedUrl = hrefMatch.group(1);
      final unescape = HtmlUnescape();
      extractedUrl = unescape.convert(extractedUrl!);
    } else {
      // 2. Try to find a URL anywhere in the text.
      final urlRegex = RegExp(r'https?:\/\/[^\s]+');
      final urlMatch = urlRegex.firstMatch(html);

      if (urlMatch != null) {
        extractedUrl = urlMatch.group(0);
      }
    }

    if (extractedUrl == null) {
      return null;
    }

    if (_isEmailAddress(extractedUrl)) {
      return null;
    }

    if (!shouldShowPreview(extractedUrl)) {
      return null;
    }

    final cacheKey = widget.event.eventId;
    if (_previewCache.containsKey(cacheKey)) {
      return _previewCache[cacheKey];
    }

    final previewData = await LinkPreviewService.getPreview(extractedUrl);

    if (previewData != null) {
      _previewCache[cacheKey] = previewData;
    }

    return previewData;
  }
}

class RedactionWidget extends StatelessWidget {
  const RedactionWidget({
    super.key,
    required this.event,
    required this.buttonTextColor,
    required this.onInfoTab,
    required this.fontSize,
  });

  final Event event;
  final Color buttonTextColor;
  final void Function(Event p1)? onInfoTab;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<User?>(
      future: event.redactedBecause?.fetchSenderUser(),
      builder: (context, snapshot) {
        final reason = event.redactedBecause?.content.tryGet<String>('reason');
        final redactedBy =
            snapshot.data?.calcDisplayname() ??
            event.redactedBecause?.senderId.localpart ??
            L10n.of(context).user;
        return _ButtonContent(
          label: reason == null
              ? L10n.of(context).redactedBy(redactedBy)
              : L10n.of(context).redactedByBecause(redactedBy, reason),
          icon: '🗑️',
          textColor: buttonTextColor.withAlpha(128),
          onPressed: () => onInfoTab!(event),
          fontSize: fontSize,
        );
      },
    );
  }
}

class _ButtonContent extends StatelessWidget {
  final void Function() onPressed;
  final String label;
  final String icon;
  final Color? textColor;
  final double fontSize;

  const _ButtonContent({
    required this.label,
    required this.icon,
    required this.textColor,
    required this.onPressed,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onPressed,
        child: Text(
          '$icon  $label',
          style: TextStyle(color: textColor, fontSize: fontSize),
        ),
      ),
    );
  }
}
