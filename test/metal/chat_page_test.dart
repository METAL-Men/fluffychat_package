// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Characterization tests for the chat page as a whole: the real `ChatPage`
// from lib/pages/chat/chat.dart, mounted below `Matrix` on a phone-sized
// screen with a fake client. Row ids refer to docs/testing/metal-test-map.md.
//
// Covers what the page draws (timeline filter, input hint, app bar) and how
// it gets hold of its room (alias, join first, one retry).

import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/metal/pages/encryption_button.dart';
import 'package:fluffychat/pages/chat/chat.dart';
import 'package:fluffychat/pages/chat/chat_event_list.dart';
import 'package:fluffychat/pages/chat/events/message.dart';
import 'package:fluffychat/pages/chat/input_bar.dart';
import 'package:fluffychat/utils/matrix_sdk_extensions/filtered_timeline_extension.dart';
import 'package:fluffychat/widgets/chat_settings_popup_menu.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

import '../helpers/fake_client.dart';
import '../helpers/fake_hive.dart';
import '../helpers/fake_rooms.dart';
import '../helpers/pump_matrix.dart';

const _roomId = '!forge:metal.men';

/// Mounts `ChatPage` for [roomId] and returns the page's context.
Future<BuildContext> _pumpChatPage(
  WidgetTester tester,
  Client client,
  String roomId,
) async {
  usePhoneScreen(tester);
  initFakeHive();
  await pumpMatrixRouter(
    tester,
    [client],
    home: ChatPage(roomId: roomId),
    routes: [landingRoute('/rooms')],
  );
  return tester.element(find.byType(ChatPage));
}

/// Mounts `ChatPage` for a room the client is in and waits for its timeline.
Future<BuildContext> _pumpOpenChat(
  WidgetTester tester,
  Client client,
  String roomId,
) async {
  final context = await _pumpChatPage(tester, client, roomId);
  await pumpWithRequests(tester);
  return context;
}

ChatController _controller(WidgetTester tester) =>
    tester.state<ChatController>(find.byType(ChatPageWithRoom));

/// A widget test of the chat page. The chat view limits its rebuilds with
/// one-second timers, so the page is taken down after the test body.
const _testChatPage = testWidgetsThenUnmount;

List<String> _joinRequests() => FakeMatrixApi.calledEndpoints.keys
    .where((k) => k.startsWith('/client/v3/join/'))
    .toList();

void main() {
  group('CHAT-2 the timeline', () {
    _testChatPage('draws the messages and leaves out the membership event', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      await syncJoinedRoom(
        tester,
        client,
        _roomId,
        name: 'Forge Group',
        timeline: [
          fakeTextMessage('Hello from Ada', id: r'$first:metal.men'),
          fakeMemberEvent(
            '@bo:metal.men',
            displayName: 'Bo',
            id: r'$bo_joined:metal.men',
          ),
          fakeTextMessage('Second message', id: r'$second:metal.men'),
        ],
      );

      await _pumpOpenChat(tester, client, _roomId);

      // The membership event is in the timeline, and the fork's own filter
      // would let it through: it is the app's ChatEventList that drops it.
      final inTimeline = _controller(
        tester,
      ).timeline!.events.filterByVisibleInGui();
      expect(
        inTimeline.map((e) => e.eventId),
        contains(r'$bo_joined:metal.men'),
      );

      expect(find.byType(ChatEventList), findsOneWidget);
      final drawn = tester
          .widgetList<Message>(find.byType(Message))
          .map((m) => m.event.eventId)
          .toSet();
      expect(drawn, {r'$first:metal.men', r'$second:metal.men'});
      expect(find.text('Hello from Ada', findRichText: true), findsOneWidget);
      expect(find.text('Second message', findRichText: true), findsOneWidget);
      expect(find.textContaining('Bo', findRichText: true), findsNothing);
    });

    _testChatPage('leaves out every hidden state event type', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await syncJoinedRoom(
        tester,
        client,
        _roomId,
        timeline: [
          fakeEvent(EventTypes.RoomCreate, {
            'creator': '@ada:metal.men',
          }, stateKey: ''),
          fakeEvent(EventTypes.RoomPowerLevels, {
            'users': {'@ada:metal.men': 100},
          }, stateKey: ''),
          fakeEvent(EventTypes.RoomJoinRules, {
            'join_rule': 'public',
          }, stateKey: ''),
          fakeEvent(EventTypes.HistoryVisibility, {
            'history_visibility': 'shared',
          }, stateKey: ''),
          fakeEvent(EventTypes.GuestAccess, {
            'guest_access': 'forbidden',
          }, stateKey: ''),
          fakeEvent(EventTypes.RoomName, {'name': 'Forge Group'}, stateKey: ''),
          fakeEvent(EventTypes.RoomTopic, {
            'topic': 'An invented topic',
          }, stateKey: ''),
          fakeEvent(EventTypes.RoomAvatar, {
            'url': 'mxc://metal.men/forge',
          }, stateKey: ''),
          fakeEvent(EventTypes.RoomCanonicalAlias, {
            'alias': '#forge:metal.men',
          }, stateKey: ''),
          fakeMemberEvent('@bo:metal.men', displayName: 'Bo'),
          fakeTextMessage('The only message', id: r'$only:metal.men'),
        ],
      );

      await _pumpOpenChat(tester, client, _roomId);

      expect(_controller(tester).timeline!.events, hasLength(11));
      expect(
        tester
            .widgetList<Message>(find.byType(Message))
            .map((m) => m.event.eventId),
        [r'$only:metal.men'],
      );
    });
  });

  group('CHAT-10 the input hint', () {
    _testChatPage('reads "Write a message", not "Unencrypted message"', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      final room = await syncJoinedRoom(tester, client, _roomId);
      expect(room.encrypted, isFalse);

      final context = await _pumpOpenChat(tester, client, _roomId);
      final l10n = L10n.of(context);

      final hint = tester
          .widget<InputBar>(find.byType(InputBar))
          .decoration
          .hintText;
      expect(hint, l10n.writeAMessage);
      expect(hint, 'Write a message…');
      expect(hint, isNot(l10n.unencryptedMessage));
      expect(find.text(l10n.unencryptedMessage), findsNothing);
      expect(find.text(l10n.encryptedMessage), findsNothing);
    });
  });

  group('CHAT-11 the app bar', () {
    _testChatPage('has the ⋮ menu but no encryption button', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await syncJoinedRoom(tester, client, _roomId, name: 'Forge Group');

      await _pumpOpenChat(tester, client, _roomId);

      expect(AppConfig.canEncrypt, isFalse);
      expect(find.byType(ChatSettingsPopupMenu), findsOneWidget);
      expect(find.byType(EncryptionButton), findsNothing);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byIcon(Icons.lock_outlined),
        ),
        findsNothing,
      );
    });

    _testChatPage('the ⋮ menu has no "Encryption" entry', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await syncJoinedRoom(tester, client, _roomId, name: 'Forge Group');
      final context = await _pumpOpenChat(tester, client, _roomId);
      final l10n = L10n.of(context);

      await tester.tap(find.byType(PopupMenuButton<ChatPopupMenuActions>));
      await tester.pumpAndSettle();

      final entries = tester
          .widgetList<PopupMenuItem<ChatPopupMenuActions>>(
            find.byType(PopupMenuItem<ChatPopupMenuActions>),
          )
          .map((item) => item.value)
          .toList();
      // (Upstream v2.11.6 took "Mute" and "Emote settings" out of this menu.)
      expect(entries, [
        ChatPopupMenuActions.details,
        ChatPopupMenuActions.search,
        ChatPopupMenuActions.leave,
      ]);
      expect(find.text(l10n.encryption), findsNothing);
      expect(find.text(l10n.chatDetails), findsOneWidget);
    });
  });

  group('CHAT-13 opening a chat', () {
    _testChatPage('by alias opens the room with that alias, without joining', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);

      await _pumpOpenChat(tester, client, fakeRoomAlias);

      expect(
        tester.widget<ChatPageWithRoom>(find.byType(ChatPageWithRoom)).room.id,
        fakeRoomId,
      );
      expect(_joinRequests(), isEmpty);
    });

    _testChatPage('the member is not in joins it first, then opens it', (
      tester,
    ) async {
      const newRoomId = '!open:metal.men';
      const joinRoute = '/client/v3/join/!open%3Ametal.men';
      final client = await pumpLoggedInClient(tester);
      FakeMatrixApi.currentApi!.api['POST']![joinRoute] = (_) => {
        'room_id': newRoomId,
      };
      expect(client.getRoomById(RoomId(newRoomId)), isNull);

      final context = await _pumpChatPage(tester, client, newRoomId);
      expect(find.text(L10n.of(context).loadingPleaseWait), findsWidgets);
      await pumpWithRequests(tester, rounds: 3);

      expect(_joinRequests(), [joinRoute]);
      // Joined, but the page waits for the room to arrive in a sync.
      expect(find.byType(ChatPageWithRoom), findsNothing);

      await syncJoinedRoom(tester, client, newRoomId, name: 'New Room');
      await pumpWithRequests(tester, rounds: 2);
      await tester.runAsync(client.oneShotSync);
      await pumpWithRequests(tester);

      expect(
        tester.widget<ChatPageWithRoom>(find.byType(ChatPageWithRoom)).room.id,
        newRoomId,
      );
    });

    _testChatPage('the member is invited to joins it first, then opens it', (
      tester,
    ) async {
      const invitedId = '!invited:metal.men';
      const joinRoute = '/client/v3/join/!invited%3Ametal.men';
      final client = await pumpLoggedInClient(tester);
      FakeMatrixApi.currentApi!.api['POST']![joinRoute] = (_) => {
        'room_id': invitedId,
      };
      final room = await syncInvitedRoom(
        tester,
        client,
        invitedId,
        name: 'Invited Group',
      );
      expect(room.membership, Membership.invite);

      await _pumpChatPage(tester, client, invitedId);
      await pumpWithRequests(tester, rounds: 3);

      expect(_joinRequests(), [joinRoute]);
      expect(find.byType(ChatPageWithRoom), findsNothing);

      await syncJoinedRoom(tester, client, invitedId, name: 'Invited Group');
      await pumpWithRequests(tester, rounds: 2);
      await tester.runAsync(client.oneShotSync);
      await pumpWithRequests(tester);

      final page = tester.widget<ChatPageWithRoom>(
        find.byType(ChatPageWithRoom),
      );
      expect(page.room.id, invitedId);
      expect(page.room.membership, Membership.join);
      // Only the one join: the chat view did not ask again.
      expect(FakeMatrixApi.calledEndpoints[joinRoute], hasLength(1));
    });

    _testChatPage('that cannot be joined is looked for once more after 3 s, '
        'and opens if it has arrived', (tester) async {
      const missingId = '!missing:metal.men';
      final client = await pumpLoggedInClient(tester);

      final context = await _pumpChatPage(tester, client, missingId);
      final l10n = L10n.of(context);
      await pumpWithRequests(tester);

      // The server refused the join; the error is shown until dismissed.
      expect(_joinRequests(), ['/client/v3/join/!missing%3Ametal.men']);
      await tester.tap(find.text(l10n.close));
      await tester.pump(const Duration(milliseconds: 500));

      // Still loading during the 3 s wait.
      await tester.pump(const Duration(milliseconds: 2400));
      expect(find.text(l10n.loadingPleaseWait), findsOneWidget);
      expect(find.byType(ChatPageWithRoom), findsNothing);

      // The room turns up before the wait is over.
      await syncJoinedRoom(tester, client, missingId, name: 'Late Room');
      await tester.pump(const Duration(seconds: 1));
      await pumpWithRequests(tester);

      expect(
        tester.widget<ChatPageWithRoom>(find.byType(ChatPageWithRoom)).room.id,
        missingId,
      );
      // No second join attempt: the retry only looks the room up again.
      expect(
        FakeMatrixApi.calledEndpoints['/client/v3/join/!missing%3Ametal.men'],
        hasLength(1),
      );
    });

    _testChatPage('that is still missing after the one retry shows the error '
        'page, and stays there', (tester) async {
      const missingId = '!missing:metal.men';
      final client = await pumpLoggedInClient(tester);

      final context = await _pumpChatPage(tester, client, missingId);
      final l10n = L10n.of(context);
      await pumpWithRequests(tester);
      await tester.tap(find.text(l10n.close));
      await tester.pump(const Duration(milliseconds: 500));

      await tester.pump(const Duration(milliseconds: 2400));
      expect(find.text(l10n.loadingPleaseWait), findsOneWidget);
      expect(find.text(l10n.oopsSomethingWentWrong), findsNothing);

      await tester.pump(const Duration(seconds: 1));
      expect(find.text(l10n.oopsSomethingWentWrong), findsOneWidget);
      expect(
        find.text(l10n.youAreNoLongerParticipatingInThisChat),
        findsOneWidget,
      );

      // The room arriving later does not bring the chat up: one retry only.
      await syncJoinedRoom(tester, client, missingId, name: 'Late Room');
      await tester.pump(const Duration(seconds: 10));
      await pumpWithRequests(tester);
      expect(find.byType(ChatPageWithRoom), findsNothing);
      expect(find.text(l10n.oopsSomethingWentWrong), findsOneWidget);
    });
  });
}
