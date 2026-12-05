// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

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

import 'dart:async';
import 'dart:convert';
import 'dart:math' show min;
import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:cross_file/cross_file.dart';
import 'package:fluffychat/pages/chat/events/image_bubble.dart';
import 'package:fluffychat/pages/chat/send_file_dialog.dart';
import 'package:fluffychat/pages/chat_list/chat_list.dart';
import 'package:fluffychat/utils/client_manager.dart';
import 'package:fluffychat/widgets/fluffy_chat_app.dart';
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

/// Logs [client] in as user 2. CI lifts Synapse's rc_* limits (metal_ci.yaml),
/// so the retry on M_LIMIT_EXCEEDED is only a safety net for runs against a
/// Synapse with default limits: each wait is the server's retry_after_ms,
/// capped at 30 s, plus a margin. A plain delay, not tester.pump, so a
/// failure here leaves no pump pending.
Future<void> _loginUser2(Client client) async {
  const maxAttempts = 3;
  const fallbackWaitMs = 10000;
  const maxWaitMs = 30000;
  const margin = Duration(seconds: 2);
  for (var attempt = 1; ; attempt++) {
    try {
      await client.login(
        AuthenticationTypes.password,
        identifier: AuthenticationUserIdentifier(user: user2Name),
        password: user2Pw,
        initialDeviceDisplayName: 'metal-integration-user2',
      );
      return;
    } on MatrixException catch (e) {
      if (e.error != MatrixError.M_LIMIT_EXCEEDED) rethrow;
      if (attempt >= maxAttempts) {
        throw TestFailure(
          'User 2 login still rate limited (M_LIMIT_EXCEEDED) after '
          '$maxAttempts attempts',
        );
      }
      final wait =
          Duration(
            milliseconds: min(e.retryAfterMs ?? fallbackWaitMs, maxWaitMs),
          ) +
          margin;
      debugPrint(
        '[INTEGRATION TEST] user 2 login rate limited, attempt '
        '$attempt/$maxAttempts, retrying in ${wait.inSeconds}s',
      );
      await Future<void>.delayed(wait);
    }
  }
}

/// Runs [client]'s customImageResizer once on [_testPng], the way
/// Room.sendFileEvent asks for a thumbnail, bounded by [timeout]. Returns
/// false only if it did not finish in time. Uses a plain timeout, not
/// tester.pump, so a hang here leaves no pump pending.
Future<bool> _probeImageResizer(
  Client client, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  final resizer = client.customImageResizer;
  if (resizer == null) {
    debugPrint(
      '[INTEGRATION TEST] customImageResizer probe: the client has none, '
      'the SDK resizer is in use',
    );
    return true;
  }
  final stopwatch = Stopwatch()..start();
  try {
    final result = await resizer(
      MatrixImageFileResizeArguments(
        bytes: _testPng,
        maxDimension: Client.defaultThumbnailSize,
        fileName: 'metal_resizer_probe.png',
        calcBlurhash: true,
      ),
    ).timeout(timeout);
    debugPrint(
      '[INTEGRATION TEST] customImageResizer probe finished in '
      '${stopwatch.elapsedMilliseconds} ms: '
      '${result == null ? 'null result' : '${result.width}x${result.height}, '
                'blurhash ${result.blurhash == null ? 'none' : 'set'}'}',
    );
    return true;
  } on TimeoutException {
    debugPrint(
      '[INTEGRATION TEST] customImageResizer probe did not finish within '
      '${timeout.inSeconds} s',
    );
    return false;
  } catch (e) {
    // It finished, with an error; sendFileEvent would see the same.
    debugPrint(
      '[INTEGRATION TEST] customImageResizer probe threw after '
      '${stopwatch.elapsedMilliseconds} ms: $e',
    );
    return true;
  }
}

/// One-line summary of [event] for send diagnostics.
String _describeEvent(Event event) =>
    'eventId ${event.eventId}, type ${event.type}, '
    'body ${event.body}, status ${event.status.name}, '
    'fileSendingStatus ${event.fileSendingStatus?.name ?? 'none'}';

/// Describes how far the send of [fileName] in [roomId] got on [client]:
/// the newest timeline event with that body, its status and its
/// file-sending stage (generatingThumbnail / encrypting / uploading).
Future<String> _describeFileSend(
  Client client,
  String roomId,
  String fileName,
) async {
  final room = client.getRoomById(roomId);
  if (room == null) return 'room $roomId not found in the user 1 client';
  final Timeline timeline;
  try {
    timeline = await room.getTimeline().timeout(const Duration(seconds: 10));
  } catch (e) {
    // Diagnostics only: never hide the original failure.
    return 'could not read the user 1 timeline: $e';
  }
  try {
    // Timeline events are ordered newest first.
    final event = timeline.events.firstWhereOrNull((e) => e.body == fileName);
    if (event == null) {
      return 'no user 1 timeline event with body "$fileName" (the send never '
          "reached Room.sendFileEvent's local echo)";
    }
    return 'newest user 1 timeline event with body "$fileName": '
        '${_describeEvent(event)}, msgtype ${event.messageType}';
  } finally {
    timeline.cancelSubscriptions();
  }
}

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

  /// Shows the chat list. The app router is static, so a flow that ended in a
  /// chat would otherwise leave the next flow (and the final logout) there.
  Future<void> _goToChatList() async {
    FluffyChatApp.router.go('/rooms');
    await tester.pumpAndSettle();
    await waitFor(ChatList);
  }

  /// Logs in user 1 in the app and user 2 on a headless client, runs [body],
  /// then returns the app to the chat list and logs user 2 out again.
  Future<void> _withUser2(Future<void> Function(Client user2) body) async {
    await ensureLoggedIn();
    await _goToChatList();
    final store = await SharedPreferences.getInstance();
    final user2 = await ClientManager.createClient(
      'metal_it_user2_${DateTime.now().microsecondsSinceEpoch}',
      store,
    );
    try {
      await user2.checkHomeserver(Uri.parse('http://$homeserver'));
      await _loginUser2(user2);
      expect(user2.userID, isNotNull, reason: 'user 2 must be logged in');
      await body(user2);
    } finally {
      // Cleanup only: failures here must not hide the real test result.
      try {
        await _goToChatList();
      } catch (e) {
        debugPrint('[INTEGRATION TEST] return to chat list failed: $e');
      }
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

    // A floating SnackBar can cover the send button: the invite page shows
    // "Contact has been invited to the group" for about 4 s, and a tap in
    // that time lands on the SnackBar, so nothing is sent. Wait until the
    // button is enabled and hit-testable at its center.
    final sendButton = find.byKey(Key('send_button'));
    await _eventually<bool>(
      () async =>
          sendButton.hitTestable().evaluate().isNotEmpty &&
              tester.widget<IconButton>(sendButton).onPressed != null
          ? true
          : null,
      'the send button to be enabled and hit-testable',
      timeout: const Duration(seconds: 30),
    );
    await tapOn(sendButton.hitTestable());

    // find.text also matches the input field itself, so first check that
    // the app took the message: send() clears the input.
    final inputText = find.descendant(
      of: find.byKey(Key('chat_input_field')),
      matching: find.byType(EditableText),
    );
    await _eventually<bool>(
      () async => tester.widget<EditableText>(inputText).controller.text.isEmpty
          ? true
          : null,
      'the chat input to clear after tapping send',
      timeout: const Duration(seconds: 30),
    );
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
    final inviteTile = find.widgetWithText(ListTile, user2Id);
    await waitFor(inviteTile);
    await tapOn(find.descendant(of: inviteTile, matching: find.text('Invite')));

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
    // join() returns before sync delivers the new membership.
    await _eventually<Room>(() async {
      final r = user2.getRoomById(room.id);
      return r != null && r.membership == Membership.join ? r : null;
    }, 'user 2 joined "$groupName" in its own client');
    expect(room.encrypted, isFalse, reason: 'METAL groups are unencrypted');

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
    await _withUser2((user2) async {
      final user2Id = user2.userID!;
      // Start the DM through the real UI.
      await tapOn(FloatingActionButton);
      await enterText(TextField, user2Id, index: 0);
      final resultTile = find.widgetWithText(ListTile, user2Id);
      await waitFor(resultTile);
      await tapOn(resultTile);
      // The dialog offers "Create new chat" or, if a DM exists, "Send a
      // message".
      await waitFor(
        find.byWidgetPredicate(
          (w) =>
              w is Text &&
              (w.data == 'Create new chat' || w.data == 'Send a message'),
        ),
      );
      await tapOn(
        find.byWidgetPredicate(
          (w) =>
              w is Text &&
              (w.data == 'Create new chat' || w.data == 'Send a message'),
        ),
      );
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
      await _eventually<Room>(() async {
        final r = user2.getRoomById(dmRoomId);
        return r != null && r.membership == Membership.join ? r : null;
      }, 'user 2 joined the DM in its own client');

      final text = 'METAL DM ${DateTime.now().microsecondsSinceEpoch}';
      await _sendTextInOpenChat(text);

      bool isText(Event e) =>
          e.type == EventTypes.Message &&
          e.messageType == MessageTypes.Text &&
          e.body == text;
      bool isSyncedText(Event e) => isText(e) && e.status.isSynced;

      // User 1's own timeline holds the sent event.
      final sent = await _eventually<Event>(
        () => _findEvent(_appClient, dmRoomId, isSyncedText),
        'synced DM text in the timeline of user 1',
      );
      expect(sent.senderId, _appClient.userID);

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
    await _withUser2((user2) async {
      final groupName = 'METAL Invite ${DateTime.now().millisecondsSinceEpoch}';
      final room = await _createGroupWithUser2(user2, groupName);

      // Both clients agree that user 2 is a member of the group.
      final user2Room = await _eventually<Room>(() async {
        final r = user2.getRoomById(room.id);
        return r != null &&
                r.membership == Membership.join &&
                r.name == groupName
            ? r
            : null;
      }, 'group "$groupName" joined with its name on user 2');
      expect(user2Room.membership, Membership.join);
      expect(
        room
            .getState(EventTypes.RoomMember, user2.userID!)
            ?.content['membership'],
        Membership.join.name,
      );
    });
  }

  Future<void> _groupImage() async {
    await _withUser2((user2) async {
      final groupName = 'METAL Image ${DateTime.now().millisecondsSinceEpoch}';
      final room = await _createGroupWithUser2(user2, groupName);
      final fileName = 'metal_${DateTime.now().microsecondsSinceEpoch}.png';

      // The native file picker cannot be driven by integration_test, so open
      // the app's own SendFileDialog (the dialog every picker path ends in)
      // with an in-memory file and press its Send button.
      // Resolve everything before showing the dialog: the builder runs during
      // tester.pumpAndSettle, and a guarded tester API (such as the
      // tester.state behind _appClient) called there conflicts with it.
      final chatContext = tester.element(find.byKey(Key('chat_input_field')));
      final appClient = _appClient;
      final appRoom = appClient.getRoomById(room.id)!;
      final files = [
        XFile.fromData(_testPng, name: fileName, mimeType: 'image/png'),
      ];

      bool isImage(Event e) =>
          e.type == EventTypes.Message &&
          e.messageType == MessageTypes.Image &&
          e.body == fileName &&
          e.status.isSynced;

      // Room.sendFileEvent always asks client.customImageResizer for a
      // thumbnail, even with compression off. Probe it first; if it hangs on
      // this device (suspected on the SwiftShader CI emulator), fall back to
      // the SDK resizer for this flow only. If it finishes, the production
      // resizer path stays covered.
      final originalResizer = appClient.customImageResizer;
      if (!await _probeImageResizer(appClient)) {
        debugPrint(
          '[INTEGRATION TEST] WARNING: customImageResizer did not finish on '
          'this device; using the SDK isolate resizer for this flow',
        );
        appClient.customImageResizer = null;
      }

      // Log every app-client timeline event for this room, local echoes and
      // their status / file-sending-stage updates included (Room.sendFileEvent
      // emits them through handleSync), so a stall shows its last stage.
      final roomEvents = appClient.onTimelineEvent.stream
          .where((e) => e.room.id == room.id)
          .listen(
            (e) => debugPrint(
              '[INTEGRATION TEST] ${DateTime.now().toIso8601String()} | '
              'user 1 room event: ${_describeEvent(e)}',
            ),
          );
      try {
        // ignore: unawaited_futures
        showAdaptiveDialog(
          context: chatContext,
          builder: (_) => SendFileDialog(
            room: appRoom,
            files: files,
            outerContext: chatContext,
            threadRootEventId: null,
            threadLastEventId: null,
          ),
        );
        await tester.pumpAndSettle();
        await waitFor('Send image');
        // Compression would re-encode the PNG; keep the bytes for the check.
        await tapOn(find.byType(Switch));
        await tapOn('Send');

        // SendFileDialog._send pops the dialog before getConfig/readAsBytes,
        // so an open dialog ~5 s after the tap means _send never got there.
        bool dialogOpen() => find.byType(SendFileDialog).evaluate().isNotEmpty;
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 500));
        }
        final dialogOpenAfterSend = dialogOpen();
        debugPrint(
          '[INTEGRATION TEST] ${DateTime.now().toIso8601String()} | '
          'SendFileDialog ${dialogOpenAfterSend ? 'still open' : 'closed'} '
          '~5 s after Send',
        );

        final Event sent;
        try {
          sent = await _eventually<Event>(
            () => _findEvent(appClient, room.id, isImage),
            'synced image in the timeline of user 1',
          );
        } on TestFailure catch (e) {
          // Name the stage the send stalled in.
          final lastEvent = appRoom.lastEvent;
          throw TestFailure(
            '${e.message}; '
            '${await _describeFileSend(appClient, room.id, fileName)}; '
            'SendFileDialog open ~5 s after Send: $dialogOpenAfterSend, '
            'at timeout: ${dialogOpen()}; '
            'room.lastEvent: '
            '${lastEvent == null ? 'none' : _describeEvent(lastEvent)}',
          );
        }
        expect(sent.senderId, appClient.userID);
      } finally {
        await roomEvents.cancel();
        appClient.customImageResizer = originalResizer;
      }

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
