// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Characterization tests for the "Create group" page (lib/pages/new_group/).
// Row ids refer to docs/testing/metal-test-map.md.

import 'dart:convert';

import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/pages/new_group/new_group.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

import '../helpers/pump_matrix.dart';

const _createRoomRoute = '/client/v3/createRoom';
const _newRoomId = '!newgroup:metal.men';

Future<GoRouter> _pumpNewGroup(WidgetTester tester, Client client) async {
  usePhoneScreen(tester);
  final router = await pumpMatrixRouter(
    tester,
    [client],
    home: const NewGroup(),
    routes: [landingRoute('/rooms/:roomid')],
  );
  await tester.pumpAndSettle();
  return router;
}

L10n _l10n(WidgetTester tester) =>
    L10n.of(tester.element(find.byType(NewGroup)));

/// The group name field; the page's other text field searches for members.
Finder _nameField(WidgetTester tester) =>
    find.widgetWithText(TextField, _l10n(tester).groupName);

/// The body of the one createRoom request the page sent.
Map<String, Object?> _createRoomBody() =>
    jsonDecode(
          FakeMatrixApi.calledEndpoints[_createRoomRoute]!.single as String,
        )
        as Map<String, Object?>;

/// Lets the page create a room: the fake server answers with [_newRoomId],
/// which the client already knows, so the SDK need not wait for a sync.
Future<void> _serveCreateRoom(WidgetTester tester, Client client) async {
  await tester.runAsync(
    () => client.handleSync(
      SyncUpdate.fromJson({
        'next_batch': 'newgroup_1',
        'rooms': {
          'join': {_newRoomId: <String, Object?>{}},
        },
      }),
    ),
  );
  FakeMatrixApi.currentApi!.api['POST']![_createRoomRoute] = (_) => {
    'room_id': _newRoomId,
  };
}

void main() {
  group('CHAT-27 the new group page', () {
    testWidgets('offers "Group" only: there is no "Space" option', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      await _pumpNewGroup(tester, client);
      final l10n = _l10n(tester);

      expect(AppConfig.canCreateNewSpace, isFalse);
      // Since 2.12.1 the page has no Group/Space choice at all.
      expect(find.byType(SegmentedButton<CreateGroupType>), findsNothing);
      expect(find.text(l10n.space), findsNothing);
      expect(find.text(l10n.spaceName), findsNothing);

      // It is the page for a group.
      expect(find.widgetWithText(AppBar, l10n.newGroup), findsOneWidget);
      expect(find.text(l10n.groupName), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, l10n.create), findsOneWidget);
      expect(find.text(l10n.newSpaceDescription), findsNothing);
    });

    testWidgets('has no encryption switch, for a private or a public group', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      await _pumpNewGroup(tester, client);
      final l10n = _l10n(tester);

      expect(find.byType(SwitchListTile), findsNothing);
      expect(find.text(l10n.invitedUsersOnly), findsOneWidget);
      expect(find.text(l10n.enableEncryption), findsNothing);
      expect(find.byIcon(Icons.lock_outlined), findsNothing);

      await tester.tap(find.text(l10n.anyoneCanJoin));
      await tester.pumpAndSettle();

      expect(find.byType(SwitchListTile), findsNothing);
      expect(find.text(l10n.enableEncryption), findsNothing);
      expect(find.byIcon(Icons.lock_outlined), findsNothing);
    });

    testWidgets('creates a private group without encryption and opens it', (
      tester,
    ) async {
      // The client says it can encrypt, so the SDK would encrypt a private
      // group unless the page says not to.
      final client = await pumpLoggedInClient(tester, claimEncryption: true);
      expect(client.encryptionEnabled, isTrue);
      await _serveCreateRoom(tester, client);
      final router = await _pumpNewGroup(tester, client);

      await tester.enterText(_nameField(tester), 'Forge Group');
      await tester.tap(find.text(_l10n(tester).create));
      await pumpWithRequests(tester);

      final body = _createRoomBody();
      expect(body['name'], 'Forge Group');
      expect(body['preset'], 'private_chat');
      expect(body['visibility'], 'private');
      expect(body.containsKey('creation_content'), isFalse);
      // No alias is asked for: the page calls the SDK's createGroupChat.
      expect(body.containsKey('room_alias_name'), isFalse);
      // Only because the page passes enableEncryption: AppConfig.canEncrypt.
      expect(jsonEncode(body), isNot(contains('m.room.encryption')));
      expect(routerLocation(router).toString(), '/rooms/!newgroup:metal.men');
    });

    testWidgets('creates a public group that can be found', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await _serveCreateRoom(tester, client);
      await _pumpNewGroup(tester, client);
      final l10n = _l10n(tester);

      await tester.enterText(_nameField(tester), 'Sailing');
      await tester.tap(find.text(l10n.anyoneCanJoin));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.create));
      await pumpWithRequests(tester);

      final body = _createRoomBody();
      expect(body['name'], 'Sailing');
      expect(body['preset'], 'public_chat');
      expect(body['visibility'], 'public');
      expect(body.containsKey('creation_content'), isFalse);
      // The SDK never encrypts a public group by itself, so this line holds
      // whatever the page passes; the private group above is the real check.
      expect(jsonEncode(body), isNot(contains('m.room.encryption')));
    });

    testWidgets('lists each found member once and invites the picked one', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      await _serveCreateRoom(tester, client);
      FakeMatrixApi
          .currentApi!
          .api['POST']!['/client/v3/user_directory/search'] = (_) => {
        'limited': false,
        'results': [
          {'user_id': '@ada:metal.men', 'display_name': 'Ada'},
          {'user_id': '@ada:metal.men', 'display_name': 'Ada'},
        ],
      };
      await _pumpNewGroup(tester, client);
      final l10n = _l10n(tester);

      await tester.enterText(
        find.widgetWithText(TextField, l10n.searchForUsers),
        'ada',
      );
      await tester.pump(const Duration(milliseconds: 600));
      await pumpWithRequests(tester);
      expect(find.widgetWithText(CheckboxListTile, 'Ada'), findsOneWidget);

      await tester.tap(find.widgetWithText(CheckboxListTile, 'Ada'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.create));
      await pumpWithRequests(tester);

      expect(_createRoomBody()['invite'], ['@ada:metal.men']);
    });
  });
}
