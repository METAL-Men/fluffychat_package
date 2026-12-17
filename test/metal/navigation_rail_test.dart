// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Characterization tests for the navigation rail tablet and web members see
// at the left edge (lib/widgets/navigation_rail.dart). Row ids refer to
// docs/testing/metal-test-map.md.

// These packages come in through the fluffychat dependency.
// ignore_for_file: depend_on_referenced_packages

import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/pages/chat_list/navi_rail_item.dart';
import 'package:fluffychat/pages/chat_list/navigation_rail.dart';
import 'package:fluffychat/pages/chat_list/start_chat_fab.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

import '../helpers/fake_rooms.dart';
import '../helpers/pump_matrix.dart';

const _spaceId = '!chapter:metal.men';

/// What the rail was asked to do through its two callbacks.
final _called = <String>[];

Widget _rail({String? activeSpaceId}) => Scaffold(
  body: Row(
    children: [
      SpacesNavigationRail(
        activeSpaceId: activeSpaceId,
        onGoToChats: () => _called.add('chats'),
        onGoToSpaceId: (id) => _called.add('space $id'),
      ),
    ],
  ),
);

/// Mounts the rail on a tablet-sized screen at [location]. The router has the
/// places the rail is shown at, each showing the rail, and landing pages for
/// the two it must not offer.
Future<GoRouter> _pumpRail(
  WidgetTester tester,
  Client client, {
  String location = '/rooms',
  String? activeSpaceId,
}) async {
  tester.view.physicalSize = const Size(1200, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _called.clear();
  final router = await pumpMatrixRouter(
    tester,
    [client],
    home: const SizedBox(),
    routes: [
      for (final path in const [
        '/rooms',
        '/rooms/group-directory',
        '/rooms/settings',
        '/rooms/settings/security',
      ])
        GoRoute(
          path: path,
          builder: (context, state) => _rail(activeSpaceId: activeSpaceId),
        ),
      landingRoute('/rooms/newspace'),
      landingRoute('/rooms/newprivatechat'),
    ],
  );
  router.go(location);
  await tester.pumpAndSettle();
  return router;
}

List<NaviRailItem> _items(WidgetTester tester) =>
    tester.widgetList<NaviRailItem>(find.byType(NaviRailItem)).toList();

NaviRailItem _item(WidgetTester tester, String toolTip) =>
    _items(tester).singleWhere((item) => item.toolTip == toolTip);

/// Tool tips of the selected items.
List<String> _selected(WidgetTester tester) => [
  for (final item in _items(tester))
    if (item.isSelected) item.toolTip,
];

L10n _l10n(WidgetTester tester) =>
    L10n.of(tester.element(find.byType(SpacesNavigationRail)));

void main() {
  group('NAV-13 the navigation rail', () {
    testWidgetsThenUnmount('has Chats, then Group Directory and Settings, and '
        'the new-chat button', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await _pumpRail(tester, client);
      final l10n = _l10n(tester);

      expect(_items(tester).map((item) => item.toolTip), [
        l10n.chats,
        'Group Directory',
        l10n.settings,
      ]);
      expect(find.byIcon(Icons.explore_outlined), findsOneWidget);
      expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
      expect(find.byType(StartChatFab), findsOneWidget);
    });

    testWidgetsThenUnmount('has no "new space" item, with or without '
        'spaces', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await _pumpRail(tester, client);
      final l10n = _l10n(tester);

      expect(AppConfig.canCreateNewSpace, isFalse);
      expect(
        _items(tester).where((item) => item.toolTip == l10n.createNewSpace),
        isEmpty,
      );
      expect(find.byIcon(Icons.add), findsNothing);

      // A space the member is in is listed between Chats and the two METAL
      // items; still nothing to create one with.
      await syncJoinedRoom(
        tester,
        client,
        _spaceId,
        name: 'Seattle Chapter',
        state: [
          fakeEvent(EventTypes.RoomCreate, {'type': 'm.space'}, stateKey: ''),
        ],
      );
      await _pumpRail(tester, client);

      expect(_items(tester).map((item) => item.toolTip), [
        l10n.chats,
        'Seattle Chapter',
        'Group Directory',
        l10n.settings,
      ]);
      expect(find.byIcon(Icons.add), findsNothing);

      _item(tester, 'Seattle Chapter').onTap();
      _item(tester, l10n.chats).onTap();
      expect(_called, ['space $_spaceId', 'chats']);
    });

    testWidgetsThenUnmount('"Chats" is selected on /rooms', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await _pumpRail(tester, client);

      expect(_selected(tester), [_l10n(tester).chats]);
      expect(find.byIcon(Icons.forum), findsOneWidget);
    });

    testWidgetsThenUnmount('on the group directory, "Group Directory" is '
        'selected and "Chats" is not', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await _pumpRail(tester, client, location: '/rooms/group-directory');

      expect(_selected(tester), ['Group Directory']);
      expect(find.byIcon(Icons.explore), findsOneWidget);
      expect(find.byIcon(Icons.forum_outlined), findsOneWidget);
      expect(find.byIcon(Icons.forum), findsNothing);
    });

    testWidgetsThenUnmount('on the settings and their sub-pages, "Settings" '
        'is selected and "Chats" is not', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await _pumpRail(tester, client, location: '/rooms/settings');
      final l10n = _l10n(tester);

      expect(_selected(tester), [l10n.settings]);
      expect(find.byIcon(Icons.settings), findsOneWidget);
      expect(find.byIcon(Icons.forum), findsNothing);

      await _pumpRail(tester, client, location: '/rooms/settings/security');

      expect(_selected(tester), [l10n.settings]);
    });

    testWidgetsThenUnmount('inside a space, only the space is selected', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      await syncJoinedRoom(
        tester,
        client,
        _spaceId,
        name: 'Seattle Chapter',
        state: [
          fakeEvent(EventTypes.RoomCreate, {'type': 'm.space'}, stateKey: ''),
        ],
      );
      await _pumpRail(tester, client, activeSpaceId: _spaceId);

      expect(_selected(tester), ['Seattle Chapter']);
    });

    testWidgetsThenUnmount('"Group Directory" goes to '
        '/rooms/group-directory and "Settings" to /rooms/settings', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      final router = await _pumpRail(tester, client);

      await tester.tap(find.byTooltip('Group Directory'));
      await tester.pumpAndSettle();
      expect(routerLocation(router).toString(), '/rooms/group-directory');

      await tester.tap(find.byTooltip(_l10n(tester).settings));
      await tester.pumpAndSettle();
      expect(routerLocation(router).toString(), '/rooms/settings');
    });
  });
}
