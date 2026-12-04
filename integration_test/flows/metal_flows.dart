// METAL: L3 integration flows (test map rows CHAT-15 .. CHAT-18).
//
// Every flow drives the real app UI as user 1 (the first user from
// integration_users.env / environment_constants.dart) and observes the
// result through a second, headless Matrix client logged in as user 2.
// Assertions go through the Matrix client (events in `room.timeline`, room
// membership), not only through UI text.
//
// The homeserver and both users come from environment_constants.dart, so the
// flows hold no hard-coded server and can later run against a staging server.

import 'dart:convert';
import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:fluffychat/pages/chat/events/image_bubble.dart';
import 'package:fluffychat/utils/client_manager.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matrix/matrix.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/environment_constants.dart';
import '../utils/fluffy_chat_tester.dart';
import 'auth_flows.dart';

/// CHAT-15: start a DM, send text, the other user sees it.
Future<void> metalDirectMessage(WidgetTester widgetTester) => widgetTester
    .startFluffyChatTest()
    .then((tester) => tester._directMessage());

/// CHAT-16: create a group, invite a user, the user accepts.
Future<void> metalGroupInvite(WidgetTester widgetTester) =>
    widgetTester.startFluffyChatTest().then((tester) => tester._groupInvite());

/// CHAT-17: send an image in a group.
Future<void> metalGroupImage(WidgetTester widgetTester) =>
    widgetTester.startFluffyChatTest().then((tester) => tester._groupImage());

/// CHAT-18: react to a message.
Future<void> metalReaction(WidgetTester widgetTester) =>
    widgetTester.startFluffyChatTest().then((tester) => tester._reaction());

/// A valid 1x1 PNG. Sent through the app's send-file path, so no native file
/// picker is needed.
final Uint8List _testPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
  '60e6kgAAAABJRU5ErkJggg==',
);

const Duration _syncTimeout = Duration(seconds: 60);

extension on FluffyChatTester {
  /// The Matrix client the app itself uses, logged in as user 1.
  Client get _appClient =>
      tester.state<MatrixState>(find.byType(Matrix)).client;

  /// Polls [probe] until it returns a non-null value. Pumps the tester between
  /// attempts, like [FluffyChatTester.waitFor].
  Future<T> _eventually<T extends Object>(
    Future<T?> Function() probe,
    String what, {
    Duration timeout = _syncTimeout,
  }) async {
    final end = DateTime.now().add(timeout);
    Object? lastError;
    while (true) {
      try {
        final value = await probe();
        if (value != null) return value;
      } catch (e) {
        lastError = e;
      }
      if (DateTime.now().isAfter(end)) {
        throw TestFailure(
          'Timed out waiting for $what'
          '${lastError == null ? '' : ' (last error: $lastError)'}',
        );
      }
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  /// Looks for an event in the room timeline of [client].
  Future<Event?> _findEvent(
    Client client,
    String roomId,
    bool Function(Event event) test,
  ) async {
    final room = client.getRoomById(roomId);
    if (room == null) return null;
    final timeline = await room.getTimeline();
    try {
      return timeline.events.firstWhereOrNull(test);
    } finally {
      timeline.cancelSubscriptions();
    }
  }

  /// Logs in user 2 on a headless client, runs [body], and logs it out again.
  Future<void> _withUser2(Future<void> Function(Client user2) body) async {
    final store = await SharedPreferences.getInstance();
    final user2 = await ClientManager.createClient(
      'metal_it_user2_${DateTime.now().microsecondsSinceEpoch}',
      store,
    );
    try {
      await user2.checkHomeserver(Uri.parse('http://$homeserver'));
      await user2.login(
        AuthenticationTypes.password,
        identifier: AuthenticationUserIdentifier(user: user2Name),
        password: user2Pw,
        initialDeviceDisplayName: 'metal-integration-user2',
      );
      expect(user2.userID, isNotNull, reason: 'user 2 must be logged in');
      await body(user2);
    } finally {
      // Cleanup only: a failed logout must not hide the real test result.
      try {
        if (user2.isLogged()) await user2.logout();
        await user2.dispose();
      } catch (e) {
        debugPrint('[INTEGRATION TEST] user 2 cleanup failed: $e');
      }
    }
  }

  /// Types [text] in the open chat and sends it through the real UI.
  Future<void> _sendTextInOpenChat(String text) async {
    await enterText(Key('chat_input_field'), text);
    await tapOn(Key('send_button'));
    await waitFor(text);
  }

  /// Creates a group through the UI, invites user 2 through the UI, lets user
  /// 2 accept, and leaves the new group's chat open. Returns user 1's room.
  Future<Room> _createGroupWithUser2(Client user2, String groupName) async {
    final user2Id = user2.userID!;

    await tapOn(FloatingActionButton);
    await tapOn('Create group');
    await enterText(TextField, groupName);
    await scrollUntilVisible('Create a group and invite users');
    await tapOn('Create a group and invite users');

    // Invite page: search for user 2 by Matrix ID and invite.
    await waitFor('Invite contact');
    await enterText(TextField, user2Id, index: 0);
    await waitFor(user2Id);
    await tapOn('Invite');

    final room = await _eventually<Room>(
      () async => _appClient.rooms.firstWhereOrNull((r) => r.name == groupName),
      'group "$groupName" in the app client',
    );

    // User 1's client records the invite for user 2.
    await _eventually<bool>(
      () async =>
          room
                  .getState(EventTypes.RoomMember, user2Id)
                  ?.content['membership'] ==
              Membership.invite.name
          ? true
          : null,
      'invite for user 2 in the room state of user 1',
    );

    // User 2 sees the invite and accepts it.
    final invited = await _eventually<Room>(() async {
      final r = user2.getRoomById(room.id);
      return r != null && r.membership == Membership.invite ? r : null;
    }, 'invite to "$groupName" on user 2');
    await invited.join();
    expect(
      user2.getRoomById(room.id)?.membership,
      Membership.join,
      reason: 'user 2 must have joined after accepting',
    );

    // User 1's client sees user 2 as joined.
    await _eventually<bool>(
      () async =>
          room
                  .getState(EventTypes.RoomMember, user2Id)
                  ?.content['membership'] ==
              Membership.join.name
          ? true
          : null,
      'user 2 joined in the room state of user 1',
    );

    // Leave the invite page and the chat's default page, open the group.
    await goBack();
    await goBack();
    await tapOn(groupName);
    await waitFor(Key('chat_input_field'));
    return room;
  }

  Future<void> _directMessage() async {
    await ensureLoggedIn();
    await _withUser2((user2) async {
      final user2Id = user2.userID!;
      // Let the app's own client share room keys with user 2's device, in
      // case the DM ends up encrypted (the SDK encrypts a DM when the other
      // user has encryption keys).
      _appClient.shareKeysWith = ShareKeysWith.all;

      // Start the DM through the real UI.
      await tapOn(FloatingActionButton);
      await enterText(TextField, user2Id, index: 0);
      await waitFor(user2Id);
      await tapOn(user2Id);
      if (await isVisible('Create new chat')) {
        await tapOn('Create new chat');
      } else {
        await tapOn('Send a message');
      }
      await waitFor(Key('chat_input_field'));

      final dmRoomId = await _eventually<String>(
        () async => _appClient.getDirectChatFromUserId(user2Id),
        'direct chat with user 2 in the app client',
      );

      // User 2 accepts the DM invite before the message is sent.
      final invited = await _eventually<Room>(() async {
        final r = user2.getRoomById(dmRoomId);
        return r != null && r.membership == Membership.invite ? r : null;
      }, 'DM invite on user 2');
      await invited.join();

      final text = 'METAL DM ${DateTime.now().microsecondsSinceEpoch}';
      await _sendTextInOpenChat(text);

      bool isText(Event e) =>
          e.type == EventTypes.Message &&
          e.messageType == MessageTypes.Text &&
          e.body == text;

      // User 1's own timeline holds the sent event.
      final sent = await _eventually<Event>(
        () => _findEvent(_appClient, dmRoomId, isText),
        'sent DM text in the timeline of user 1',
      );
      expect(sent.senderId, _appClient.userID);
      expect(sent.status.isSynced, isTrue, reason: 'event must be on server');

      // User 2's timeline holds the same message from user 1.
      final received = await _eventually<Event>(
        () => _findEvent(user2, dmRoomId, isText),
        'DM text in the timeline of user 2',
      );
      expect(received.senderId, _appClient.userID);
      expect(received.body, text);
      expect(received.messageType, MessageTypes.Text);
      expect(
        user2.getRoomById(dmRoomId)?.isDirectChat,
        isTrue,
        reason: 'the room must be a direct chat for user 2',
      );
    });
  }

  Future<void> _groupInvite() async {
    await ensureLoggedIn();
    await _withUser2((user2) async {
      final groupName = 'METAL Invite ${DateTime.now().millisecondsSinceEpoch}';
      final room = await _createGroupWithUser2(user2, groupName);

      // Both clients agree that user 2 is a member of the group.
      final user2Room = user2.getRoomById(room.id)!;
      expect(user2Room.membership, Membership.join);
      expect(user2Room.name, groupName);
      expect(
        room
            .getState(EventTypes.RoomMember, user2.userID!)
            ?.content['membership'],
        Membership.join.name,
      );
    });
  }

  Future<void> _groupImage() async {
    await ensureLoggedIn();
    await _withUser2((user2) async {
      final groupName = 'METAL Image ${DateTime.now().millisecondsSinceEpoch}';
      final room = await _createGroupWithUser2(user2, groupName);
      final fileName = 'metal_${DateTime.now().microsecondsSinceEpoch}.png';

      // The UI path starts in a native file picker that integration_test
      // cannot drive. Send through the same call the app's send-file dialog
      // makes (Room.sendFileEvent) instead.
      await room.sendFileEvent(
        MatrixImageFile(
          bytes: _testPng,
          name: fileName,
          mimeType: 'image/png',
          width: 1,
          height: 1,
        ),
      );

      bool isImage(Event e) =>
          e.type == EventTypes.Message &&
          e.messageType == MessageTypes.Image &&
          e.body == fileName;

      final sent = await _eventually<Event>(
        () => _findEvent(_appClient, room.id, isImage),
        'sent image in the timeline of user 1',
      );
      expect(sent.status.isSynced, isTrue, reason: 'event must be on server');

      final received = await _eventually<Event>(
        () => _findEvent(user2, room.id, isImage),
        'image in the timeline of user 2',
      );
      expect(received.senderId, _appClient.userID);
      expect(received.messageType, MessageTypes.Image);
      expect(received.content['url'], startsWith('mxc://'));
      expect(
        (received.content['info'] as Map?)?['mimetype'],
        'image/png',
        reason: 'image info must carry the mime type',
      );
      // The uploaded media can be downloaded by the other user, unchanged.
      final downloaded = await received.downloadAndDecryptAttachment();
      expect(downloaded.bytes, _testPng);

      // The app's chat view shows the image.
      await waitFor(find.byType(ImageBubble));
    });
  }

  Future<void> _reaction() async {
    await ensureLoggedIn();
    await _withUser2((user2) async {
      final groupName = 'METAL React ${DateTime.now().millisecondsSinceEpoch}';
      final room = await _createGroupWithUser2(user2, groupName);
      final text = 'METAL react ${DateTime.now().microsecondsSinceEpoch}';
      await _sendTextInOpenChat(text);

      bool isText(Event e) =>
          e.type == EventTypes.Message &&
          e.messageType == MessageTypes.Text &&
          e.body == text;

      final target = await _eventually<Event>(
        () => _findEvent(user2, room.id, isText),
        'message to react to in the timeline of user 2',
      );

      // React through the UI: long press selects the message and shows the
      // quick reaction picker; the picker emoji is sent with
      // Room.sendReaction.
      const emoji = '👍';
      await tester.longPress(find.text(text));
      await tester.pumpAndSettle();
      if (!await isVisible(emoji)) {
        // Fallback for layouts where a tap selects the message.
        await tester.tap(find.text(text));
        await tester.pumpAndSettle();
      }
      await tapOn(emoji);

      Future<Event?> findReaction(Client client) async {
        final r = client.getRoomById(room.id);
        if (r == null) return null;
        final timeline = await r.getTimeline();
        try {
          final message = timeline.events.firstWhereOrNull(
            (e) => e.eventId == target.eventId,
          );
          return message
              ?.aggregatedEvents(timeline, RelationshipTypes.reaction)
              .firstWhereOrNull(
                (e) =>
                    (e.content['m.relates_to'] as Map?)?['key'] == emoji &&
                    e.senderId == _appClient.userID,
              );
        } finally {
          timeline.cancelSubscriptions();
        }
      }

      final onUser1 = await _eventually<Event>(
        () => findReaction(_appClient),
        'reaction in the timeline of user 1',
      );
      expect(onUser1.type, EventTypes.Reaction);
      final onUser2 = await _eventually<Event>(
        () => findReaction(user2),
        'reaction in the timeline of user 2',
      );
      expect(onUser2.type, EventTypes.Reaction);
      expect(
        (onUser2.content['m.relates_to'] as Map)['event_id'],
        target.eventId,
        reason: 'the reaction must relate to the message that was reacted to',
      );
    });
  }
}
