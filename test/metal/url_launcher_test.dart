// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Tests for the paths of METAL's Matrix-link handling
// (lib/utils/url_launcher.dart) that join_by_link_test.dart leaves out, and
// for one fork caller that used upstream's handling before the one-layer
// move. Row ids refer to docs/testing/metal-test-map.md.
//
// join_by_link_test.dart has the two main cases: a link to a room the member
// has not joined shows the join dialog, and a link to a joined room opens it.

import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/metal/utils/room_name_resolver.dart';
import 'package:fluffychat/utils/url_launcher.dart';
import 'package:fluffychat/widgets/adaptive_dialogs/public_room_dialog.dart';
import 'package:fluffychat/widgets/adaptive_dialogs/show_ok_cancel_alert_dialog.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:flutter/material.dart';
import 'package:flutter_linkify/flutter_linkify.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:matrix/matrix.dart';

import '../helpers/fake_client.dart';
import '../helpers/fake_rooms.dart';
import '../helpers/pump_matrix.dart';

const _roomId = '!forge:metal.men';
const _roomLink = 'https://matrix.to/#/!forge:metal.men';
const _joinRoute = '/client/v3/join/!forge%3Ametal.men';
const _publicRoomsRoute = '/client/v3/publicRooms?server=metal.men';

/// Puts the room in the public-room list of metal.men.
void _listRoom() {
  FakeMatrixApi.currentApi!.api['POST']![_publicRoomsRoute] = (_) => {
    'chunk': [
      {
        'room_id': _roomId,
        'name': 'Forge Group',
        'num_joined_members': 12,
        'world_readable': false,
        'guest_can_join': false,
      },
    ],
  };
}

void _serveJoin() {
  FakeMatrixApi.currentApi!.api['POST']![_joinRoute] = (_) => {
    'room_id': _roomId,
  };
}

int _joinRequests() => FakeMatrixApi.calledEndpoints[_joinRoute]?.length ?? 0;

/// A page with one button that runs [onPressed].
Widget _buttonPage(void Function(BuildContext context) onPressed) => Scaffold(
  body: Builder(
    builder: (context) => TextButton(
      onPressed: () => onPressed(context),
      child: const Text('go'),
    ),
  ),
);

Future<void> _tapGo(WidgetTester tester) async {
  await tester.tap(find.text('go'));
  await pumpWithRequests(tester);
  await tester.pumpAndSettle();
}

L10n _l10n(WidgetTester tester) =>
    L10n.of(tester.element(find.byType(Scaffold).first));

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

  group('CHAT-26 the second question, "Join <room>"', () {
    testWidgets('when accepted, joins once and opens the room with its id '
        'escaped', (tester) async {
      usePhoneScreen(tester);
      final client = await pumpLoggedInClient(tester);
      _listRoom();
      _serveJoin();
      final router = await pumpMatrixRouter(
        tester,
        [client],
        home: _buttonPage(
          (context) => UrlLauncher(context, _roomLink).launchUrl(),
        ),
        routes: [landingRoute('/rooms/:roomid')],
      );
      await _tapGo(tester);
      expect(find.byType(PublicRoomDialog), findsOneWidget);

      // Closing the join dialog without joining brings up the question.
      await tester.tapAt(const Offset(5, 5));
      await pumpWithRequests(tester);
      await tester.pumpAndSettle();
      expect(find.text('Join Forge Group'), findsOneWidget);
      expect(_joinRequests(), 0);

      await tester.tap(find.text(_l10n(tester).ok));
      await pumpWithRequests(tester);
      // The launcher waits two seconds for the room to come down the sync.
      await tester.pump(const Duration(seconds: 2));
      await pumpWithRequests(tester);
      await tester.pumpAndSettle();

      expect(_joinRequests(), 1);
      expect(find.byType(Dialog), findsNothing);
      // Escaped in the location (Dart leaves '!' as it is), and the route
      // still gets the plain id.
      expect(routerLocation(router).toString(), '/rooms/!forge%3Ametal.men');
      expect(
        router.routerDelegate.currentConfiguration.pathParameters['roomid'],
        _roomId,
      );
    });
  });

  group('CHAT-26 where Matrix is below the navigator', () {
    testWidgets('a link to a room the member is not in still shows the join '
        'dialog, with Matrix above it', (tester) async {
      usePhoneScreen(tester);
      final client = await pumpLoggedInClient(tester);
      final store = await initFakeAppSettings();
      _listRoom();
      // `Matrix` is part of the page, so a dialog pushed on the navigator is
      // not below it unless the dialog brings `Matrix` along.
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => Matrix(
              clients: [client],
              store: store,
              child: _buttonPage(
                (context) => UrlLauncher(context, _roomLink).launchUrl(),
              ),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
        ),
      );
      await pumpL10n(tester);

      await _tapGo(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(PublicRoomDialog), findsOneWidget);
      expect(
        find.ancestor(
          of: find.byType(PublicRoomDialog),
          matching: find.byType(Matrix),
        ),
        findsOneWidget,
      );
      expect(_dialogName(tester), 'Forge Group');
      expect(_joinRequests(), 0);
    });
  });

  group('CHAT-26 a Matrix link in the text of a fork dialog', () {
    testWidgets('to a room the member was only invited to shows the join '
        'dialog instead of opening the room', (tester) async {
      usePhoneScreen(tester);
      final client = await pumpLoggedInClient(tester);
      await syncInvitedRoom(tester, client, _roomId, name: 'Forge Group');
      _listRoom();
      final router = await pumpMatrixRouter(
        tester,
        [client],
        home: _buttonPage(
          (context) => showOkCancelAlertDialog(
            context: context,
            title: 'An invented notice',
            message: 'Come to $_roomLink',
          ),
        ),
        routes: [landingRoute('/rooms/:roomid')],
      );
      await _tapGo(tester);

      // A tap on the link in the dialog's text.
      tester.widget<SelectableLinkify>(find.byType(SelectableLinkify)).onOpen!(
        UrlElement(_roomLink),
      );
      await pumpWithRequests(tester);
      await tester.pumpAndSettle();

      expect(find.byType(PublicRoomDialog), findsOneWidget);
      expect(_dialogName(tester), 'Forge Group');
      expect(routerLocation(router).toString(), '/');
      expect(_joinRequests(), 0);
    });
  });
}
