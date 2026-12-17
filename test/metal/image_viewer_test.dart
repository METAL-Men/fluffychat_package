// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Tests for forwarding an image from the image viewer. A tap on an image in
// the timeline opens lib/metal/pages/image_viewer_wrapper.dart, which builds
// METAL's lib/pages/image_viewer/image_viewer.dart. Its forward button closes
// the viewer, asks for a room in a small dialog over the chat
// (lib/metal/pages/room_selection_dialog.dart) and sends the image to that
// room directly. Upstream opens the share dialog and goes to the chosen room.

import 'dart:convert';

import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/metal/pages/image_viewer_wrapper.dart';
import 'package:fluffychat/metal/pages/room_selection_dialog.dart';
import 'package:fluffychat/pages/image_viewer/image_viewer.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:fluffychat/widgets/share_scaffold_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

import '../helpers/fake_rooms.dart';
import '../helpers/pump_matrix.dart';

const _sourceRoomId = '!forge:metal.men';
// The room the fake server accepts messages for.
const _targetRoomId = '!1234:fakeServer.notExisting';

const _imageContent = <String, Object?>{
  'msgtype': 'm.image',
  'body': 'holiday.png',
  'url': 'mxc://metal.men/holiday',
  'info': {'mimetype': 'image/png', 'w': 640, 'h': 480, 'size': 1234},
};

/// The bodies of the messages sent to [roomId] so far.
List<Map<String, Object?>> _sentTo(String roomId) => [
  for (final entry in FakeMatrixApi.calledEndpoints.entries)
    if (entry.key.startsWith(
      '/client/v3/rooms/${Uri.encodeComponent(roomId)}/send/m.room.message/',
    ))
      for (final body in entry.value)
        jsonDecode(body as String) as Map<String, Object?>,
];

/// Mounts a page in a room with one image, opens the image viewer the way a
/// tap on the image does, and returns the router.
Future<GoRouter> _openViewer(WidgetTester tester, Client client) async {
  usePhoneScreen(tester);
  final room = await syncJoinedRoom(
    tester,
    client,
    _sourceRoomId,
    name: 'Forge Group',
  );
  await syncJoinedRoom(tester, client, _targetRoomId, name: 'Anvil Group');
  final event = Event.fromJson(
    fakeEvent(EventTypes.Message, _imageContent),
    room,
  );
  final router = await pumpMatrixRouter(
    tester,
    [client],
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () {
            final matrixWidget = Matrix.of(context);
            showDialog<void>(
              context: context,
              builder: (_) => Matrix(
                clients: matrixWidget.widget.clients,
                store: matrixWidget.store,
                child: ImageViewerWrapper(event, outerContext: context),
              ),
            );
          },
          child: const Text('open image'),
        ),
      ),
    ),
    routes: [landingRoute('/rooms/:roomid')],
  );
  await tester.tap(find.text('open image'));
  await pumpWithRequests(tester);
  expect(find.byType(ImageViewer), findsOneWidget);
  return router;
}

void main() {
  group('forwarding from the image viewer', () {
    testWidgets('closes the viewer and asks for a room in a dialog over the '
        'chat', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await _openViewer(tester, client);

      await tester.tap(find.byIcon(Icons.reply_outlined));
      await pumpWithRequests(tester);

      expect(find.byType(ImageViewer), findsNothing);
      expect(find.byType(ShareScaffoldDialog), findsNothing);
      expect(find.byType(RoomSelectionDialog), findsOneWidget);
      // A small dialog, not a full page.
      expect(
        find.ancestor(
          of: find.byType(RoomSelectionDialog),
          matching: find.byType(Dialog),
        ),
        findsOneWidget,
      );
      // The dialog was given the image and the viewer's clients.
      final dialog = tester.widget<RoomSelectionDialog>(
        find.byType(RoomSelectionDialog),
      );
      expect(dialog.content, _imageContent);
      expect(dialog.clients, [client]);
      final rooms = find.descendant(
        of: find.byType(RoomSelectionDialog),
        matching: find.byType(ListTile),
      );
      expect(
        tester.widgetList<ListTile>(rooms).map((t) => (t.title! as Text).data),
        containsAll(['Forge Group', 'Anvil Group']),
      );
      // Nothing chosen yet, so no Forward button.
      expect(find.byType(ElevatedButton), findsNothing);
    });

    testWidgets('sends the image to the chosen room and stays where it '
        'was', (tester) async {
      final client = await pumpLoggedInClient(tester);
      final router = await _openViewer(tester, client);
      await tester.tap(find.byIcon(Icons.reply_outlined));
      await pumpWithRequests(tester);
      final l10n = L10n.of(tester.element(find.byType(RoomSelectionDialog)));

      await tester.ensureVisible(find.text('Anvil Group'));
      await tester.tap(find.text('Anvil Group'));
      await tester.pump();
      await tester.tap(find.widgetWithText(ElevatedButton, l10n.forward));
      await pumpWithRequests(tester);

      expect(find.byType(RoomSelectionDialog), findsNothing);
      expect(_sentTo(_targetRoomId), [_imageContent]);
      expect(_sentTo(_sourceRoomId), isEmpty);
      expect(find.text('Message forwarded to Anvil Group'), findsOneWidget);
      // Sent directly: the chosen room is not opened.
      expect(routerLocation(router).toString(), '/');
    });

    testWidgets('sends nothing when the room dialog is closed', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await _openViewer(tester, client);
      await tester.tap(find.byIcon(Icons.reply_outlined));
      await pumpWithRequests(tester);

      await tester.tap(
        find.descendant(
          of: find.byType(RoomSelectionDialog),
          matching: find.byIcon(Icons.close),
        ),
      );
      await pumpWithRequests(tester);

      expect(find.byType(RoomSelectionDialog), findsNothing);
      expect(_sentTo(_targetRoomId), isEmpty);
      expect(_sentTo(_sourceRoomId), isEmpty);
    });
  });
}
