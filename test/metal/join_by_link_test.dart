// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Characterization tests for links to rooms (lib/utils/url_launcher.dart)
// and the join dialog they lead to
// (lib/widgets/adaptive_dialogs/public_room_dialog.dart). Row ids refer to
// docs/testing/metal-test-map.md.
//
// A link is opened the way a tap on it in a message opens it:
// `UrlLauncher(context, link).launchUrl()`.

// url_launcher_platform_interface comes in through url_launcher.
// ignore_for_file: depend_on_referenced_packages

import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/metal/utils/room_name_resolver.dart';
import 'package:fluffychat/metal/utils/show_matrix_dialog.dart';
import 'package:fluffychat/utils/url_launcher.dart';
import 'package:fluffychat/widgets/adaptive_dialogs/adaptive_dialog_action.dart';
import 'package:fluffychat/widgets/adaptive_dialogs/public_room_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../helpers/fake_rooms.dart';
import '../helpers/fake_url_launcher.dart';
import '../helpers/join_dialog.dart';
import '../helpers/pump_matrix.dart';

const _roomId = '!forge:metal.men';
const _roomLink = 'https://matrix.to/#/!forge:metal.men';
const _joinRoute = '/client/v3/join/!forge%3Ametal.men';
const _knockRoute = '/client/v3/knock/!forge%3Ametal.men';
const _publicRoomsRoute = '/client/v3/publicRooms?server=metal.men';

/// The room as the server's public-room list has it.
Map<String, Object?> _listed({String? joinRule, String? roomType}) => {
  'room_id': _roomId,
  'name': 'Forge Group',
  'join_rule': ?joinRule,
  'room_type': ?roomType,
  'num_joined_members': 12,
  'world_readable': false,
  'guest_can_join': false,
};

/// Puts the room in the public-room list of metal.men.
void _listRoom() {
  FakeMatrixApi.currentApi!.api['POST']![_publicRoomsRoute] = (_) => {
    'chunk': [_listed()],
  };
}

void _serveJoin() {
  FakeMatrixApi.currentApi!.api['POST']![_joinRoute] = (_) => {
    'room_id': _roomId,
  };
}

int _joinRequests() => FakeMatrixApi.calledEndpoints[_joinRoute]?.length ?? 0;

/// Mounts a page with one button that runs [onPressed], and a router that
/// knows the chat list and the chat page.
Future<GoRouter> _pumpButton(
  WidgetTester tester,
  Client client,
  void Function(BuildContext context) onPressed,
) async {
  usePhoneScreen(tester);
  return pumpMatrixRouter(
    tester,
    [client],
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => onPressed(context),
          child: const Text('go'),
        ),
      ),
    ),
    routes: [landingRoute('/rooms'), landingRoute('/rooms/:roomid')],
  );
}

/// Opens [link] and waits for what it sets off.
Future<GoRouter> _openLink(
  WidgetTester tester,
  Client client,
  String link,
) async {
  final router = await _pumpButton(
    tester,
    client,
    (context) => UrlLauncher(context, link).launchUrl(),
  );
  await tester.tap(find.text('go'));
  await pumpWithRequests(tester);
  await tester.pumpAndSettle();
  return router;
}

/// Shows the join dialog for a public-room list entry, as the group
/// directory does.
Future<GoRouter> _openDialogFor(
  WidgetTester tester,
  Client client,
  Map<String, Object?> listed,
) async {
  final router = await _pumpButton(
    tester,
    client,
    (context) => showMatrixDialog<bool>(
      context: context,
      builder: (_) => PublicRoomDialog(
        roomAlias: _roomId,
        chunk: PublishedRoomsChunk.fromJson(listed),
      ),
    ),
  );
  await tester.tap(find.text('go'));
  await pumpWithRequests(tester);
  await tester.pumpAndSettle();
  return router;
}

L10n _l10n(WidgetTester tester) =>
    L10n.of(tester.element(find.byType(Scaffold).first));

/// The label of the button at the bottom of the join dialog (Report, Copy
/// and Share above it are built from the same widget).
String? _dialogButton(WidgetTester tester) => tester
    .widget<Text>(
      find.descendant(
        of: find
            .descendant(
              of: find.byType(PublicRoomDialog),
              matching: find.byType(AdaptiveDialogInkWell),
            )
            .last,
        matching: find.byType(Text),
      ),
    )
    .data;

Finder _dialogButtonFinder() => find
    .descendant(
      of: find.byType(PublicRoomDialog),
      matching: find.byType(AdaptiveDialogInkWell),
    )
    .last;

Future<void> _tapDialogButton(WidgetTester tester) async {
  await tester.tap(_dialogButtonFinder());
  await pumpWithRequests(tester);
  await tester.pumpAndSettle();
}

void main() {
  setUp(RoomNameResolver.clearCache);
  tearDown(RoomNameResolver.clearCache);

  group('CHAT-26 a link to a room the member is in', () {
    testWidgets('opens the room, with no dialog and no join', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await syncJoinedRoom(tester, client, _roomId, name: 'Forge Group');

      final router = await _openLink(tester, client, _roomLink);

      expect(routerLocation(router).toString(), '/rooms/!forge:metal.men');
      expect(find.byType(PublicRoomDialog), findsNothing);
      expect(_joinRequests(), 0);
    });

    testWidgets('given as men.metal://chat/ opens the room too', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      await syncJoinedRoom(tester, client, _roomId, name: 'Forge Group');

      final router = await _openLink(
        tester,
        client,
        'men.metal://chat/!forge:metal.men',
      );

      expect(routerLocation(router).toString(), '/rooms/!forge:metal.men');
    });

    testWidgets('given by alias opens the room', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await syncJoinedRoom(
        tester,
        client,
        _roomId,
        name: 'Forge Group',
        state: [
          fakeEvent(EventTypes.RoomCanonicalAlias, {
            'alias': '#forge:metal.men',
          }, stateKey: ''),
        ],
      );

      final router = await _openLink(
        tester,
        client,
        'https://matrix.to/#/#forge:metal.men',
      );

      expect(routerLocation(router).toString(), '/rooms/!forge:metal.men');
      expect(find.byType(PublicRoomDialog), findsNothing);
    });

    testWidgets('with an event id opens the room at that event', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      await syncJoinedRoom(tester, client, _roomId, name: 'Forge Group');

      final router = await _openLink(
        tester,
        client,
        'https://matrix.to/#/!forge:metal.men/\$event1:metal.men',
      );

      expect(
        routerLocation(router).toString(),
        '/rooms/!forge:metal.men?event=%24event1%3Ametal.men',
      );
    });
  });

  group('CHAT-26 a link that is not a Matrix link', () {
    testWidgets('opens in the browser, with no dialog and no join', (
      tester,
    ) async {
      final launcher = useFakeUrlLauncher();
      final client = await pumpLoggedInClient(tester);

      final router = await _openLink(
        tester,
        client,
        'https://metal.men/events?month=3',
      );

      expect(launcher.launched, [
        (
          'https://metal.men/events?month=3',
          PreferredLaunchMode.externalApplication,
        ),
      ]);
      expect(find.byType(PublicRoomDialog), findsNothing);
      expect(find.byType(Dialog), findsNothing);
      expect(routerLocation(router).toString(), '/');
      expect(_joinRequests(), 0);
    });
  });

  group('CHAT-26 a link to a room the member is not in', () {
    testWidgets('shows the join dialog with the room\'s name, and does not '
        'open the chat', (tester) async {
      final client = await pumpLoggedInClient(tester);
      _listRoom();

      final router = await _openLink(tester, client, _roomLink);

      expect(find.byType(PublicRoomDialog), findsOneWidget);
      expect(
        tester
            .widget<PublicRoomDialog>(find.byType(PublicRoomDialog))
            .roomAlias,
        _roomId,
      );
      expect(joinDialogName(tester), 'Forge Group');
      expect(_dialogButton(tester), _l10n(tester).joinRoom);
      expect(routerLocation(router).toString(), '/');
      expect(_joinRequests(), 0);
    });

    testWidgets('that the member was only invited to also shows the join '
        'dialog instead of an empty chat', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await syncInvitedRoom(tester, client, _roomId, name: 'Forge Group');
      expect(
        client.getRoomById(RoomId(_roomId))!.membership,
        Membership.invite,
      );
      _listRoom();

      final router = await _openLink(tester, client, _roomLink);

      expect(find.byType(PublicRoomDialog), findsOneWidget);
      expect(joinDialogName(tester), 'Forge Group');
      expect(routerLocation(router).toString(), '/');
    });

    testWidgets('joining from the dialog opens the room without asking a '
        'second time', (tester) async {
      final client = await pumpLoggedInClient(tester);
      // Known from the invite, so the SDK need not wait for a sync after
      // joining.
      await syncInvitedRoom(tester, client, _roomId, name: 'Forge Group');
      _listRoom();
      _serveJoin();
      final router = await _openLink(tester, client, _roomLink);

      await _tapDialogButton(tester);

      expect(_joinRequests(), 1);
      expect(routerLocation(router).toString(), '/rooms/!forge:metal.men');
      expect(find.byType(PublicRoomDialog), findsNothing);
      // No "Join <room>?" question on top of the chat.
      expect(find.byType(Dialog), findsNothing);
      expect(find.text('Join Forge Group'), findsNothing);
      expect(find.textContaining('Join room'), findsNothing);
    });

    testWidgets('closing the dialog without joining asks once more, by the '
        'room\'s name (today)', (tester) async {
      final client = await pumpLoggedInClient(tester);
      _listRoom();
      _serveJoin();
      final router = await _openLink(tester, client, _roomLink);

      // A tap outside the dialog.
      await tester.tapAt(const Offset(5, 5));
      await pumpWithRequests(tester);
      await tester.pumpAndSettle();

      expect(find.byType(PublicRoomDialog), findsNothing);
      expect(find.text('Join Forge Group'), findsOneWidget);
      expect(find.text('Join room !forge:metal.men'), findsNothing);
      expect(_joinRequests(), 0);

      await tester.tap(find.text(_l10n(tester).cancel));
      await pumpWithRequests(tester);
      await tester.pumpAndSettle();

      expect(_joinRequests(), 0);
      expect(routerLocation(router).toString(), '/');
    });
  });

  group('CHAT-26 the join dialog says', () {
    testWidgets('"Knock" for a knock room the member is not in', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);

      await _openDialogFor(tester, client, _listed(joinRule: 'knock'));

      expect(joinDialogName(tester), 'Forge Group');
      expect(_dialogButton(tester), _l10n(tester).knock);
    });

    testWidgets('"Knock" for a knock room the member was only invited '
        'to', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await syncInvitedRoom(tester, client, _roomId, name: 'Forge Group');

      await _openDialogFor(tester, client, _listed(joinRule: 'knock'));

      expect(_dialogButton(tester), _l10n(tester).knock);
    });

    testWidgets('"Join room" for a knock room the member is already in', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      await syncJoinedRoom(tester, client, _roomId, name: 'Forge Group');

      await _openDialogFor(tester, client, _listed(joinRule: 'knock'));

      expect(_dialogButton(tester), _l10n(tester).joinRoom);
    });

    testWidgets('"Join room" for a public room and "Join space" for a '
        'space', (tester) async {
      final client = await pumpLoggedInClient(tester);

      await _openDialogFor(tester, client, _listed(joinRule: 'public'));
      expect(_dialogButton(tester), _l10n(tester).joinRoom);

      await _openDialogFor(tester, client, _listed(roomType: 'm.space'));
      expect(_dialogButton(tester), _l10n(tester).joinSpace);
    });
  });

  group('CHAT-26 the join dialog\'s button', () {
    testWidgets('knocks, closes the dialog and says "You have knocked"', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      FakeMatrixApi.currentApi!.api['POST']![_knockRoute] = (_) => {
        'room_id': _roomId,
      };
      final router = await _openDialogFor(
        tester,
        client,
        _listed(joinRule: 'knock'),
      );
      final l10n = _l10n(tester);

      await _tapDialogButton(tester);

      expect(FakeMatrixApi.calledEndpoints[_knockRoute], hasLength(1));
      expect(_joinRequests(), 0);
      expect(find.byType(PublicRoomDialog), findsNothing);
      expect(find.text(l10n.youHaveKnocked), findsOneWidget);
      expect(find.text(l10n.pleaseWaitUntilInvited), findsOneWidget);
      expect(routerLocation(router).toString(), '/');
    });

    testWidgets('opens a room the member is already in without joining '
        'again', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await syncJoinedRoom(tester, client, _roomId, name: 'Forge Group');
      _serveJoin();
      final router = await _openDialogFor(
        tester,
        client,
        _listed(joinRule: 'public'),
      );

      await _tapDialogButton(tester);

      expect(_joinRequests(), 0);
      expect(routerLocation(router).toString(), '/rooms/!forge:metal.men');
    });

    testWidgets('joins a room the member has left', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await syncJoinedRoom(tester, client, _roomId, name: 'Forge Group');
      await tester.runAsync(
        () => client.handleSync(
          SyncUpdate.fromJson({
            'next_batch': 'left_1',
            'rooms': {
              'leave': {_roomId: <String, Object?>{}},
            },
          }),
        ),
      );
      _serveJoin();
      final router = await _openDialogFor(
        tester,
        client,
        _listed(joinRule: 'public'),
      );

      // Since matrix 16 the client no longer knows a room it has left
      // (getRoomById is null), so after joining the dialog waits for the room
      // to arrive in a sync.
      expect(client.getRoomById(RoomId(_roomId)), isNull);
      await tester.tap(_dialogButtonFinder());
      await pumpWithRequests(tester, rounds: 3);
      expect(_joinRequests(), 1);
      await syncJoinedRoom(tester, client, _roomId, name: 'Forge Group');
      await pumpWithRequests(tester, rounds: 2);
      await tester.runAsync(client.oneShotSync);
      await pumpWithRequests(tester);
      await tester.pumpAndSettle();

      expect(_joinRequests(), 1);
      expect(routerLocation(router).toString(), '/rooms/!forge:metal.men');
    });
  });
}
