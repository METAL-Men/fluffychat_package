// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Characterization tests for what is drawn inside a message bubble
// (lib/pages/chat/events/message_content.dart and the image, video and audio
// bubbles next to it). Row ids refer to docs/testing/metal-test-map.md.
//
// Link previews are answered by a MockClient, so no request leaves the
// machine. The preview rules are private to the widget; they are read here
// from the outside: a preview is "wanted" when the widget asks the preview
// service for the page, and "shown" when the card appears.

import 'package:fluffychat/pages/chat/events/audio_player.dart';
import 'package:fluffychat/pages/chat/events/file_send_status_indicator.dart';
import 'package:fluffychat/pages/chat/events/html_message.dart';
import 'package:fluffychat/pages/chat/events/image_bubble.dart';
import 'package:fluffychat/pages/chat/events/message_content.dart';
import 'package:fluffychat/pages/chat/events/video_player.dart';
import 'package:fluffychat/widgets/play_pause_icon.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

import '../helpers/fake_rooms.dart';
import '../helpers/pump_matrix.dart';

const _roomId = '!forge:metal.men';

/// A page every preview request is answered with.
const _ogHtml = '''
<html><head>
<title>Plain title</title>
<meta property="og:title" content="An invented page">
<meta property="og:description" content="What the page says.">
</head><body></body></html>''';

/// Pumps a `MessageContent` for [event] and lets its preview request finish.
/// Returns the pages the preview service was asked for.
Future<List<String>> _pumpContent(
  WidgetTester tester,
  Client client,
  Map<String, Object?> event, {
  bool selected = false,
}) async {
  final room = await syncJoinedRoom(tester, client, _roomId, timeline: [event]);
  final timeline = (await tester.runAsync(room.getTimeline))!;
  addTearDown(timeline.cancelSubscriptions);
  final asked = <String>[];
  // The widget asks for the preview again on every rebuild, so all pumps stay
  // inside runWithClient.
  await http.runWithClient(
    () async {
      await tester.pumpWidget(const SizedBox());
      await pumpMatrix(
        tester,
        [client],
        child: Scaffold(
          body: SingleChildScrollView(
            child: MessageContent(
              timeline.events.firstWhere((e) => e.eventId == event['event_id']),
              timeline: timeline,
              textColor: Colors.black,
              linkColor: Colors.blue,
              borderRadius: BorderRadius.circular(12),
              selected: selected,
              bigEmojis: const {},
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
    },
    () => MockClient((request) async {
      // The service fetches other sites through a proxy; the page asked for
      // is in the query.
      asked.add(request.url.queryParameters['url'] ?? request.url.toString());
      return http.Response(_ogHtml, 200);
    }),
  );
  return asked;
}

/// A message event whose file is still being sent.
Event _sendingFile(
  Room room,
  String msgtype, {
  FileSendingStatus? status,
  Map<String, Object?> info = const {},
}) => Event.fromJson(
  fakeEvent(
    EventTypes.Message,
    {
      'msgtype': msgtype,
      'body': 'holiday.file',
      'url': 'mxc://metal.men/holiday',
      'info': info,
    },
    unsigned: {if (status != null) fileSendingStatusKey: status.name},
  ),
  room,
);

Future<void> _pumpBubble(
  WidgetTester tester,
  Client client,
  Widget bubble,
) async {
  await tester.pumpWidget(const SizedBox());
  await pumpMatrix(tester, [
    client,
  ], child: Scaffold(body: Center(child: bubble)));
  await pumpWithRequests(tester, rounds: 3);
}

void main() {
  group('CHAT-5 a selected message', () {
    testWidgets('passes limitHeight: false, an unselected one true', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      final long = List.generate(80, (i) => 'Line ${i + 1}').join('\n');

      await _pumpContent(tester, client, fakeTextMessage(long));
      var html = tester.widget<HtmlMessage>(find.byType(HtmlMessage));
      expect(html.limitHeight, isTrue);
      expect(find.byType(TextButton), findsOneWidget);

      await _pumpContent(tester, client, fakeTextMessage(long), selected: true);
      html = tester.widget<HtmlMessage>(find.byType(HtmlMessage));
      expect(html.limitHeight, isFalse);
      expect(find.byType(TextButton), findsNothing);
    });
  });

  group('CHAT-22 link previews', () {
    testWidgets('no preview is asked for member-only metal.men pages, Matrix '
        'ids on metal.men, or e-mail addresses', (tester) async {
      final client = await pumpLoggedInClient(tester);

      for (final event in [
        fakeTextMessage('Read https://metal.men/daily today'),
        fakeTextMessage('Edit it at https://metal.men/profile-manager'),
        fakeTextMessage('See http://metal.men/'),
        fakeTextMessage('Join https://matrix.to/#/!abc:metal.men'),
        fakeTextMessage('Ask https://matrix.to/#/@ada:metal.men'),
        fakeTextMessage(
          'Write to Ada',
          formattedBody: '<a href="mailto:ada@example.org">Write to Ada</a>',
        ),
        fakeTextMessage(
          'ada@example.org',
          formattedBody: '<a href="ada@example.org">ada@example.org</a>',
        ),
        fakeTextMessage('No link in this one'),
      ]) {
        final asked = await _pumpContent(tester, client, event);

        final body = (event['content']! as Map)['body'];
        expect(asked, isEmpty, reason: '$body');
        expect(find.text('An invented page'), findsNothing, reason: '$body');
      }
    });

    testWidgets('a preview is shown for metal.men/events, connect. and '
        'media.metal.men, zoom.us and other sites', (tester) async {
      final client = await pumpLoggedInClient(tester);

      for (final url in [
        'https://metal.men/events/spring-retreat',
        'https://metal.men/events',
        'https://connect.metal.men/#/rooms',
        'https://media.metal.men/video/1',
        'https://zoom.us/j/123456',
        'https://example.org/articles/first-post',
      ]) {
        final asked = await _pumpContent(
          tester,
          client,
          fakeTextMessage('Have a look: $url'),
        );

        expect(asked, [url], reason: url);
        expect(find.text('An invented page'), findsOneWidget, reason: url);
        expect(find.text('What the page says.'), findsOneWidget, reason: url);
        expect(find.text(Uri.parse(url).host), findsOneWidget, reason: url);
      }
    });

    // The rules list metal-men.zoom.us as blocked, but "zoom.us/" is checked
    // first and matches it too, so today these links do get a preview.
    testWidgets('metal-men.zoom.us links get a preview today, though the '
        'rules mean to block them', (tester) async {
      final client = await pumpLoggedInClient(tester);
      const url = 'https://metal-men.zoom.us/j/123456';

      final asked = await _pumpContent(
        tester,
        client,
        fakeTextMessage('Tonight: $url'),
      );

      expect(asked, [url]);
      expect(find.text('An invented page'), findsOneWidget);
    });

    testWidgets('the link in a formatted message is the one previewed', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);

      final asked = await _pumpContent(
        tester,
        client,
        fakeTextMessage(
          'the article',
          formattedBody:
              'Read <a href="https://example.org/a?x=1&amp;y=2">the article</a>',
        ),
      );

      expect(asked, ['https://example.org/a?x=1&y=2']);
      expect(find.text('An invented page'), findsOneWidget);
    });
  });

  group('CHAT-6 while a file is sending', () {
    testWidgets('an image bubble shows the send-status indicator', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      final room = await syncJoinedRoom(tester, client, _roomId);

      for (final (status, icon) in [
        (FileSendingStatus.generatingThumbnail, Icons.compress_outlined),
        (FileSendingStatus.encrypting, Icons.lock_outlined),
        (FileSendingStatus.uploading, Icons.upload_outlined),
      ]) {
        await _pumpBubble(
          tester,
          client,
          ImageBubble(
            _sendingFile(room, MessageTypes.Image, status: status),
            width: 200,
            height: 150,
          ),
        );

        final indicator = find.byType(FileSendStatusIndicator);
        expect(indicator, findsOneWidget, reason: status.name);
        expect(
          find.descendant(of: indicator, matching: find.byIcon(icon)),
          findsOneWidget,
          reason: status.name,
        );
        expect(
          find.descendant(
            of: indicator,
            matching: find.byType(CircularProgressIndicator),
          ),
          findsOneWidget,
        );
      }
    });

    testWidgets('an image bubble has no indicator once the file is sent', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      final room = await syncJoinedRoom(tester, client, _roomId);

      await _pumpBubble(
        tester,
        client,
        ImageBubble(
          _sendingFile(room, MessageTypes.Image),
          width: 200,
          height: 150,
        ),
      );

      expect(find.byType(ImageBubble), findsOneWidget);
      expect(find.byType(FileSendStatusIndicator), findsNothing);
    });

    testWidgets('a video bubble shows the indicator in place of the play '
        'button', (tester) async {
      final client = await pumpLoggedInClient(tester);
      final room = await syncJoinedRoom(tester, client, _roomId);
      const info = {'w': 640, 'h': 360, 'duration': 61000};

      await _pumpBubble(
        tester,
        client,
        EventVideoPlayer(
          _sendingFile(
            room,
            MessageTypes.Video,
            status: FileSendingStatus.uploading,
            info: info,
          ),
        ),
      );
      final indicator = find.byType(FileSendStatusIndicator);
      expect(indicator, findsOneWidget);
      expect(
        find.descendant(
          of: indicator,
          matching: find.byIcon(Icons.upload_outlined),
        ),
        findsOneWidget,
      );
      expect(find.byType(CircleAvatar), findsOneWidget);

      await _pumpBubble(
        tester,
        client,
        EventVideoPlayer(_sendingFile(room, MessageTypes.Video, info: info)),
      );
      expect(find.byType(FileSendStatusIndicator), findsNothing);
      // The play (or, off mobile, download) button is back.
      expect(find.byType(CircleAvatar), findsOneWidget);
    });

    testWidgets('an audio bubble shows the indicator in place of the play '
        'button', (tester) async {
      final client = await pumpLoggedInClient(tester);
      final room = await syncJoinedRoom(tester, client, _roomId);
      const info = {'duration': 5000};
      Widget player(FileSendingStatus? status) => AudioPlayerWidget(
        _sendingFile(room, MessageTypes.Audio, status: status, info: info),
        color: Colors.black,
        linkColor: Colors.blue,
        fontSize: 16,
      );

      await _pumpBubble(tester, client, player(FileSendingStatus.uploading));
      final indicator = find.byType(FileSendStatusIndicator);
      expect(indicator, findsOneWidget);
      expect(
        find.descendant(
          of: indicator,
          matching: find.byIcon(Icons.upload_outlined),
        ),
        findsOneWidget,
      );
      expect(find.byType(PlayPauseIcon), findsNothing);

      await _pumpBubble(tester, client, player(null));
      expect(find.byType(FileSendStatusIndicator), findsNothing);
      expect(find.byType(PlayPauseIcon), findsOneWidget);
    });
  });
}
