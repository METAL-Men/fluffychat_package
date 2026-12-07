// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Tests for what METAL changed in the join dialog
// (lib/widgets/adaptive_dialogs/public_room_dialog.dart) and
// join_by_link_test.dart does not cover. The dialog is opened the way the
// chat list's search opens it for a public-room result: with the entry of
// the public-room list, through showMatrixDialog. Row ids refer to
// docs/testing/metal-test-map.md.

import 'package:fluffychat/metal/utils/room_name_resolver.dart';
import 'package:fluffychat/metal/utils/show_matrix_dialog.dart';
import 'package:fluffychat/widgets/adaptive_dialogs/adaptive_dialog_action.dart';
import 'package:fluffychat/widgets/adaptive_dialogs/public_room_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:matrix/matrix.dart';

import '../helpers/fake_rooms.dart';
import '../helpers/pump_matrix.dart';

const _roomId = '!forge:metal.men';

/// The room as the server's public-room list has it.
Map<String, Object?> _listed({String? name, String? roomType}) => {
  'room_id': _roomId,
  'name': ?name,
  'room_type': ?roomType,
  'num_joined_members': 12,
  'world_readable': false,
  'guest_can_join': false,
};

/// Shows the join dialog for a public-room list entry, as the chat list's
/// search does.
Future<GoRouter> _openDialogFor(
  WidgetTester tester,
  Client client,
  Map<String, Object?> listed,
) async {
  usePhoneScreen(tester);
  final chunk = PublishedRoomsChunk.fromJson(listed);
  final router = await pumpMatrixRouter(
    tester,
    [client],
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => showMatrixDialog(
            context: context,
            builder: (c) => PublicRoomDialog(
              roomAlias: chunk.canonicalAlias ?? chunk.roomId,
              chunk: chunk,
            ),
          ),
          child: const Text('go'),
        ),
      ),
    ),
    routes: [landingRoute('/rooms'), landingRoute('/rooms/:roomid')],
  );
  await tester.tap(find.text('go'));
  await pumpWithRequests(tester);
  await tester.pumpAndSettle();
  return router;
}

/// The name at the top of the join dialog: its only 16-point text.
String? _dialogName(WidgetTester tester) => tester
    .widgetList<Text>(
      find.descendant(
        of: find.byType(PublicRoomDialog),
        matching: find.byType(Text),
      ),
    )
    .singleWhere((text) => text.style?.fontSize == 16)
    .data;

void main() {
  setUp(RoomNameResolver.clearCache);
  tearDown(RoomNameResolver.clearCache);

  group('CHAT-26 the join dialog for a public-room list entry', () {
    testWidgets('without a name shows the name the client knows the room '
        'by, not its id', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await syncInvitedRoom(tester, client, _roomId, name: 'Forge Group');

      await _openDialogFor(tester, client, _listed());

      expect(_dialogName(tester), 'Forge Group');
    });

    testWidgets('for a space puts its chat list on top of the page, '
        'so that back returns', (tester) async {
      final client = await pumpLoggedInClient(tester);
      // A space the client knows is opened without a join request, so the
      // test needs no sync after one.
      await syncInvitedRoom(tester, client, _roomId, name: 'Forge Chapter');
      final router = await _openDialogFor(
        tester,
        client,
        _listed(name: 'Forge Chapter', roomType: 'm.space'),
      );

      await tester.tap(
        find
            .descendant(
              of: find.byType(PublicRoomDialog),
              matching: find.byType(AdaptiveDialogInkWell),
            )
            .last,
      );
      await pumpWithRequests(tester);
      await tester.pumpAndSettle();

      expect(find.byType(PublicRoomDialog), findsNothing);
      // A pushed page does not change the router's own location, so the
      // landing page says where it is.
      const spacePage = 'opened /rooms?spaceId=!forge:metal.men';
      expect(find.text(spacePage), findsOneWidget);
      expect(router.canPop(), isTrue);

      router.pop();
      await tester.pumpAndSettle();

      expect(find.text(spacePage), findsNothing);
      expect(find.text('go'), findsOneWidget);
    });
  });
}
