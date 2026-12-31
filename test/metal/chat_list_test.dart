// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Characterization tests for the chat list: a row
// (lib/pages/chat_list/chat_list_item.dart), the list body before the first
// sync (chat_list_body.dart) and the account menu
// (client_chooser_button.dart). Row ids refer to
// docs/testing/metal-test-map.md.
//
// LIST-7 and LIST-8 mount the real `ChatList` page below `Matrix`.

// These packages come in through the fluffychat dependency.
// ignore_for_file: depend_on_referenced_packages

import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/metal/utils/metal_utils.dart';
import 'package:fluffychat/metal/utils/room_name_resolver.dart';
import 'package:fluffychat/pages/chat_list/chat_list.dart';
import 'package:fluffychat/pages/chat_list/chat_list_item.dart';
import 'package:fluffychat/pages/chat_list/client_chooser_button.dart';
import 'package:fluffychat/pages/chat_list/dummy_chat_list_item.dart';
import 'package:fluffychat/pages/chat_list/unread_bubble.dart';
import 'package:fluffychat/utils/date_time_extension.dart';
import 'package:fluffychat/widgets/avatar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

import '../helpers/fake_client.dart';
import '../helpers/fake_rooms.dart';
import '../helpers/pump_matrix.dart';

const _roomId = '!forge:metal.men';

final _theme = ThemeData(
  colorScheme: const ColorScheme.light(
    onSurface: Color(0xFF101112),
    error: Color(0xFFE10000),
  ),
);

/// Pumps one chat list row for [room] and returns its context.
Future<BuildContext> _pumpRow(
  WidgetTester tester,
  Client client,
  Room room,
) async {
  await pumpMatrix(
    tester,
    [client],
    child: Theme(
      data: _theme,
      child: Scaffold(body: ChatListItem(room, onTap: () {})),
    ),
  );
  // The preview is filled in by two nested futures.
  await pumpWithRequests(tester);
  return tester.element(find.byType(ChatListItem));
}

/// Every piece of text in the row, top to bottom, leaving out the initials
/// in the avatar.
List<String?> _rowTexts(WidgetTester tester) => find
    .descendant(of: find.byType(ChatListItem), matching: find.byType(Text))
    .evaluate()
    .where((e) => e.findAncestorWidgetOfExactType<Avatar>() == null)
    .map((e) => (e.widget as Text).data)
    .toList();

/// The time at the right of the row's title: the only 11-point text there.
Text _timeText(WidgetTester tester) => tester
    .widgetList<Text>(
      find.descendant(
        of: find.byType(ChatListItem),
        matching: find.byType(Text),
      ),
    )
    .singleWhere((text) => text.style?.fontSize == 11);

ListTile _tile(WidgetTester tester) => tester.widget<ListTile>(
  find.descendant(
    of: find.byType(ChatListItem),
    matching: find.byType(ListTile),
  ),
);

/// Mounts the real chat list page on a phone-sized screen.
Future<GoRouterLocation> _pumpChatList(
  WidgetTester tester,
  Client client,
) async {
  usePhoneScreen(tester);
  final router = await pumpMatrixRouter(
    tester,
    [client],
    home: const ChatList(activeChat: null),
    routes: [landingRoute(AppConfig.metalConnectRoutePath)],
  );
  await pumpWithRequests(tester);
  return () => routerLocation(router).toString();
}

typedef GoRouterLocation = String Function();

/// A widget test of the chat list page. The list limits its rebuilds with
/// one-second timers, so the page is taken down after the test body.
const _testChatList = testWidgetsThenUnmount;

void main() {
  setUp(RoomNameResolver.clearCache);
  tearDown(RoomNameResolver.clearCache);

  group('LIST-4 a chat list row', () {
    testWidgets('shows the time in normal weight when the room is read', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      final room = await syncJoinedRoom(
        tester,
        client,
        _roomId,
        name: 'Forge Group',
        timeline: [fakeTextMessage('Hello', sender: fakeUserId)],
      );
      expect(room.hasNewMessages, isFalse);

      final context = await _pumpRow(tester, client, room);

      final time = _timeText(tester);
      expect(
        time.data,
        room.latestEventReceivedTime.localizedTimeShort(context),
      );
      expect(time.style!.fontWeight, isNull);
      expect(time.style!.color, isNull);
    });

    testWidgets('shows the time in bold onSurface when there is a '
        'notification count', (tester) async {
      final client = await pumpLoggedInClient(tester);
      final room = await syncJoinedRoom(
        tester,
        client,
        _roomId,
        name: 'Forge Group',
        timeline: [fakeTextMessage('Hello', sender: fakeUserId)],
        notificationCount: 2,
      );

      await _pumpRow(tester, client, room);

      expect(_timeText(tester).style!.fontWeight, FontWeight.bold);
      expect(_timeText(tester).style!.color, _theme.colorScheme.onSurface);
    });

    testWidgets('shows the time in bold when the room is marked unread or '
        'has new messages', (tester) async {
      final client = await pumpLoggedInClient(tester);
      final marked = await syncJoinedRoom(
        tester,
        client,
        _roomId,
        name: 'Forge Group',
        markedUnread: true,
      );
      await _pumpRow(tester, client, marked);
      expect(_timeText(tester).style!.fontWeight, FontWeight.bold);

      final fresh = await syncJoinedRoom(
        tester,
        client,
        '!fresh:metal.men',
        name: 'Fresh Group',
        timeline: [fakeTextMessage('New here')],
      );
      expect(fresh.hasNewMessages, isTrue);
      expect(fresh.notificationCount, 0);
      await tester.pumpWidget(const SizedBox());
      await _pumpRow(tester, client, fresh);
      expect(_timeText(tester).style!.fontWeight, FontWeight.bold);
    });

    testWidgets('shows the time in bold error colour when highlighted', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      final room = await syncJoinedRoom(
        tester,
        client,
        _roomId,
        name: 'Forge Group',
        notificationCount: 1,
        highlightCount: 1,
      );

      await _pumpRow(tester, client, room);

      expect(_timeText(tester).style!.fontWeight, FontWeight.bold);
      expect(_timeText(tester).style!.color, _theme.colorScheme.error);
    });

    testWidgets('previews the last message, with the sender in a group', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      final room = await syncJoinedRoom(
        tester,
        client,
        _roomId,
        name: 'Forge Group',
        state: [fakeMemberEvent('@ada:metal.men', displayName: 'Ada')],
        timeline: [fakeTextMessage('See you at the forge')],
      );

      await _pumpRow(tester, client, room);

      expect(_tile(tester).subtitle, isNotNull);
      expect(_rowTexts(tester).first, 'Forge Group');
      expect(_rowTexts(tester).last, 'Ada: See you at the forge');
    });

    testWidgets('has no preview line when the last event is of a hidden '
        'type', (tester) async {
      final client = await pumpLoggedInClient(tester);
      final room = await syncJoinedRoom(
        tester,
        client,
        _roomId,
        name: 'Forge Group',
        timeline: [fakeTextMessage('See you at the forge')],
      );

      for (final hidden in [
        fakeMemberEvent('@bo:metal.men', displayName: 'Bo'),
        fakeEvent(EventTypes.RoomName, {'name': 'Forge Group'}, stateKey: ''),
        fakeEvent(EventTypes.RoomTopic, {'topic': 'Invented'}, stateKey: ''),
      ]) {
        // The SDK itself only makes messages the last event; an older cache
        // or a different SDK setting can leave a state event there.
        // ignore: invalid_use_of_internal_member
        room.lastEvent = Event.fromJson(hidden, room);
        expect(
          MetalUtils.getListOfEventsToHide(),
          contains(room.lastEvent!.type),
        );

        await tester.pumpWidget(const SizedBox());
        final context = await _pumpRow(tester, client, room);

        expect(_tile(tester).subtitle, isNull, reason: room.lastEvent!.type);
        expect(_rowTexts(tester), [
          'Forge Group',
          room.latestEventReceivedTime.localizedTimeShort(context),
        ]);
        // The unread dot lives in the preview line, so it goes too.
        expect(find.byType(UnreadBubble), findsNothing);
      }
    });

    testWidgets('shows room ids and aliases in the preview as room names', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      await syncJoinedRoom(
        tester,
        client,
        '!known:metal.men',
        name: 'Iron Circle',
      );
      final room = await syncJoinedRoom(
        tester,
        client,
        _roomId,
        name: 'Forge Group',
        state: [fakeMemberEvent('@ada:metal.men', displayName: 'Ada')],
        timeline: [
          fakeTextMessage(
            'Moved to !known:metal.men and $fakeRoomAlias, not !gone:metal.men',
          ),
        ],
      );
      final aliasName = client
          .getRoomByAlias(RoomAlias(fakeRoomAlias))!
          .getLocalizedDisplayname();

      await _pumpRow(tester, client, room);

      final preview = _rowTexts(tester).last!;
      expect(
        preview,
        'Ada: Moved to Iron Circle and $aliasName, not Room gone',
      );
      expect(preview, isNot(contains('!known:metal.men')));
      expect(preview, isNot(contains('!gone:metal.men')));
    });

    testWidgets('shows nothing for a redacted last message', (tester) async {
      final client = await pumpLoggedInClient(tester);
      final room = await syncJoinedRoom(
        tester,
        client,
        _roomId,
        name: 'Forge Group',
        timeline: [
          fakeTextMessage('Said too much', id: r'$regret:metal.men'),
          fakeEvent(EventTypes.Redaction, {'redacts': r'$regret:metal.men'})
            ..['redacts'] = r'$regret:metal.men',
        ],
      );
      expect(room.lastEvent!.eventId, r'$regret:metal.men');
      expect(room.lastEvent!.redacted, isTrue);

      final context = await _pumpRow(tester, client, room);

      // The preview line is still there (it holds the unread dot), but it has
      // no text: not the message, and no "message deleted" note either.
      expect(_tile(tester).subtitle, isNotNull);
      expect(_rowTexts(tester), [
        'Forge Group',
        room.latestEventReceivedTime.localizedTimeShort(context),
      ]);
      expect(find.byType(UnreadBubble), findsOneWidget);
    });
  });

  group('LIST-7 before the first sync has finished', () {
    _testChatList('with no rooms yet, the list shows placeholders', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester, holdFirstSync: true);
      expect(client.prevBatch, isNull);
      expect(client.rooms, isEmpty);

      await _pumpChatList(tester, client);

      expect(find.byType(DummyChatListItem), findsNWidgets(4));
      expect(find.byType(ChatListItem), findsNothing);
    });

    _testChatList('rooms the client already has are listed at once, with no '
        'placeholders', (tester) async {
      final client = await pumpLoggedInClient(tester, holdFirstSync: true);
      await syncJoinedRoom(
        tester,
        client,
        _roomId,
        name: 'Forge Group',
        timeline: [fakeTextMessage('See you at the forge')],
      );
      await syncJoinedRoom(
        tester,
        client,
        '!known:metal.men',
        name: 'Iron Circle',
      );
      // Still no finished sync.
      expect(client.prevBatch, isNull);
      expect(client.rooms, hasLength(2));

      await _pumpChatList(tester, client);

      expect(find.byType(DummyChatListItem), findsNothing);
      expect(
        tester
            .widgetList<ChatListItem>(find.byType(ChatListItem))
            .map((item) => item.room.id)
            .toSet(),
        {_roomId, '!known:metal.men'},
      );
      expect(find.text('Forge Group'), findsOneWidget);
      expect(find.text('Iron Circle'), findsOneWidget);
    });

    _testChatList('rooms that arrive while the list is open replace the '
        'placeholders', (tester) async {
      final client = await pumpLoggedInClient(tester, holdFirstSync: true);
      await _pumpChatList(tester, client);
      expect(find.byType(DummyChatListItem), findsNWidgets(4));

      await syncJoinedRoom(tester, client, _roomId, name: 'Forge Group');
      // The list redraws at most once a second.
      await tester.pump(const Duration(seconds: 2));
      await pumpWithRequests(tester);

      expect(client.prevBatch, isNull);
      expect(find.byType(DummyChatListItem), findsNothing);
      expect(find.byType(ChatListItem), findsOneWidget);
    });

    _testChatList('after the first sync the list shows the rooms', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      expect(client.prevBatch, isNotNull);

      await _pumpChatList(tester, client);

      expect(find.byType(DummyChatListItem), findsNothing);
      expect(find.byType(ChatListItem), findsWidgets);
    });
  });

  group('LIST-8 the account menu', () {
    Future<void> openMenu(WidgetTester tester) async {
      await tester.tap(find.byType(ClientChooserButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    List<PopupMenuItem> menuItems(WidgetTester tester) => tester
        .widgetList<PopupMenuItem>(
          find.byWidgetPredicate((widget) => widget is PopupMenuItem),
        )
        .toList();

    _testChatList('has METAL Connect first, then new group, status and '
        'settings, then the account', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await _pumpChatList(tester, client);
      final l10n = L10n.of(tester.element(find.byType(ChatList)));

      await openMenu(tester);

      expect(menuItems(tester).map((item) => item.value), [
        SettingsAction.metalConnect,
        SettingsAction.newGroup,
        SettingsAction.setStatus,
        SettingsAction.settings,
        client,
      ]);
      expect(find.text('METAL Connect'), findsOneWidget);
      expect(find.text(l10n.createGroup), findsOneWidget);
      expect(find.text(l10n.setStatus), findsOneWidget);
      expect(find.text(l10n.settings), findsOneWidget);
    });

    _testChatList('has no invite, add-account, archive or support entry, and '
        'no bundle edit button', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await _pumpChatList(tester, client);
      final l10n = L10n.of(tester.element(find.byType(ChatList)));

      await openMenu(tester);

      expect(AppConfig.canInviteUsers, isFalse);
      expect(AppConfig.canAddAccounts, isFalse);
      final values = menuItems(tester).map((item) => item.value);
      expect(values, isNot(contains(SettingsAction.invite)));
      expect(values, isNot(contains(SettingsAction.addAccount)));
      expect(values, isNot(contains(SettingsAction.archive)));
      expect(find.text(l10n.inviteContact), findsNothing);
      expect(find.text(l10n.addAccount), findsNothing);
      expect(find.text(l10n.archive), findsNothing);
      expect(find.text(l10n.supportFluffyChat), findsNothing);
      expect(find.byIcon(Icons.favorite), findsNothing);
      expect(find.byIcon(Icons.archive_outlined), findsNothing);
      expect(find.byIcon(Icons.person_add_outlined), findsNothing);
      // The pencil is the "set status" icon; no account row has a button.
      final menu = find.byWidgetPredicate((widget) => widget is PopupMenuItem);
      expect(
        find.descendant(of: menu, matching: find.byType(IconButton)),
        findsNothing,
      );
      expect(
        find.descendant(of: menu, matching: find.byIcon(Icons.edit_outlined)),
        findsOneWidget,
      );
    });

    _testChatList('"METAL Connect" goes to /metal-connect', (tester) async {
      final client = await pumpLoggedInClient(tester);
      final location = await _pumpChatList(tester, client);
      expect(AppConfig.metalConnectRoutePath, '/metal-connect');

      await openMenu(tester);
      await tester.tap(find.text('METAL Connect'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      expect(location(), '/metal-connect');
      expect(find.text('opened /metal-connect'), findsOneWidget);
    });
  });
}
