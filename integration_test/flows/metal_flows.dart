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

import 'dart:convert';
import 'dart:math' show min;
import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:cross_file/cross_file.dart';
import 'package:fluffychat/pages/chat/events/image_bubble.dart';
import 'package:fluffychat/pages/chat/send_file_dialog.dart';
import 'package:fluffychat/pages/chat/sticker_picker_dialog.dart';
import 'package:fluffychat/pages/chat_list/chat_list.dart';
import 'package:fluffychat/utils/client_manager.dart';
import 'package:fluffychat/widgets/fluffy_chat_app.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/environment_constants.dart';
import '../utils/app_matrix.dart';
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

/// CHAT-19: invite a user from the invite screen, the user sees the invite.
Future<void> metalInviteScreen(WidgetTester widgetTester) =>
    widgetTester.startFluffyChatTest().then((tester) => tester._inviteScreen());

/// CHAT-20: the sticker tab of the reaction picker.
Future<void> metalStickerTab(WidgetTester widgetTester) =>
    widgetTester.startFluffyChatTest().then((tester) => tester._stickerTab());

/// CHAT-21: rotate an image in the editor of the send dialog and send it.
Future<void> metalImageEditor(WidgetTester widgetTester) =>
    widgetTester.startFluffyChatTest().then((tester) => tester._imageEditor());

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

/// One-line summary of [event] for send diagnostics. Shows the raw
/// content body: Event.body substitutes a fallback text for an empty one.
String _describeEvent(Event event) =>
    'eventId ${event.eventId}, type ${event.type}, '
    'msgtype ${event.messageType}, '
    'content.body ${jsonEncode(event.content['body'])}, '
    'status ${event.status.name}, '
    'fileSendingStatus ${event.fileSendingStatus?.name ?? 'none'}';

/// Looks up the newest event in [client]'s timeline of [roomId] whose body
/// is [fileName] and describes its status and file-sending stage
/// (generatingThumbnail / encrypting / uploading).
Future<String> _describeFileSend(
  Client client,
  String roomId,
  String fileName,
) async {
  final room = client.getRoomById(RoomId(roomId));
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
      return 'no event with body "$fileName" in the user 1 timeline';
    }
    return 'newest user 1 timeline event with body "$fileName": '
        '${_describeEvent(event)}';
  } catch (e) {
    return 'diagnostic failed: $e';
  } finally {
    timeline.cancelSubscriptions();
  }
}

/// Failure-only diagnostics for an image send that did not sync: the
/// timeline lookup, whether SendFileDialog is still open (its _send pops it
/// before getConfig/readAsBytes, so open means _send never got that far)
/// and room.lastEvent. Never throws: an error is returned as text, so the
/// caller's TestFailure always keeps its original message.
Future<String> _imageSendDiagnostics(
  Client client,
  Room room,
  String fileName,
) async {
  try {
    final lastEvent = room.lastEvent;
    final dialogOpen = find.byType(SendFileDialog).evaluate().isNotEmpty;
    return '${await _describeFileSend(client, room.id, fileName)}; '
        'SendFileDialog open at timeout: $dialogOpen; '
        'room.lastEvent: '
        '${lastEvent == null ? 'none' : _describeEvent(lastEvent)}';
  } catch (e) {
    return 'diagnostic failed: $e';
  }
}

extension on FluffyChatTester {
  /// The Matrix client the app itself uses, logged in as user 1.
  Client get _appClient => tester.state<MatrixState>(findAppMatrix()).client;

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
    final room = client.getRoomById(RoomId(roomId));
    if (room == null) return null;
    final timeline = await room.getTimeline();
    try {
      return timeline.events.firstWhereOrNull(test);
    } finally {
      timeline.cancelSubscriptions();
    }
  }

  /// The membership of [userId] as synced to the database. A room that is only
  /// partly loaded keeps new members out of `room.getState`, and nothing on
  /// METAL's chat page loads them because it hides the membership lines.
  Future<Membership?> _storedMembership(Room room, String userId) async =>
      (await room.client.database.getUser(UserId(userId), room))?.membership;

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
        // router.go does not dismiss modals on the root navigator (dialogs
        // and bottom sheets), so a failure with one open would cascade.
        final anyContext = tester.element(find.byType(Scaffold).first);
        Navigator.of(
          anyContext,
          rootNavigator: true,
        ).popUntil((route) => route is! PopupRoute);
        await tester.pumpAndSettle();
      } catch (e) {
        debugPrint('[INTEGRATION TEST] closing popups failed: $e');
      }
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

  /// Creates a group through the UI with user 2 selected on the new group
  /// page, lets user 2 accept, and leaves the new group's chat open. Returns
  /// user 1's room.
  Future<Room> _createGroupWithUser2(Client user2, String groupName) async {
    final user2Id = user2.userID!;

    await tapOn(FloatingActionButton);
    await tapOn('Create group');
    await enterText(TextField, groupName, index: 0);

    // Search for user 2 by Matrix ID on the same page and select them.
    await enterText(TextField, user2Id, index: 1);
    final userTile = find.widgetWithText(CheckboxListTile, user2Id);
    await waitFor(userTile);
    await tapOn(userTile);
    await waitFor(FilterChip);
    await tapOn('Create');
    await waitFor(Key('chat_input_field'));

    final room = await _eventually<Room>(
      () async => _appClient.rooms.firstWhereOrNull((r) => r.name == groupName),
      'group "$groupName" in the app client',
    );

    // User 1's client records the invite for user 2.
    await _eventually<bool>(
      () async => await _storedMembership(room, user2Id) == Membership.invite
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
      () async => await _storedMembership(room, user2Id) == Membership.join
          ? true
          : null,
      'user 2 joined in the room state of user 1',
    );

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
        final r = user2.getRoomById(RoomId(dmRoomId));
        return r != null && r.membership == Membership.invite ? r : null;
      }, 'DM invite on user 2');
      await invited.join();
      await _eventually<Room>(() async {
        final r = user2.getRoomById(RoomId(dmRoomId));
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
        user2.getRoomById(RoomId(dmRoomId))?.isDirectChat,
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
      // On IO platforms XFile.fromData ignores `name` and derives it from
      // `path` (cross_file io.dart), so without a path the body was ''.
      final files = [
        XFile.fromData(
          _testPng,
          path: fileName,
          name: fileName,
          mimeType: 'image/png',
        ),
      ];
      expect(files.single.name, fileName);

      bool isImage(Event e) =>
          e.type == EventTypes.Message &&
          e.messageType == MessageTypes.Image &&
          e.body == fileName &&
          e.status.isSynced;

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
      // Compression (the first switch, the second is "Spoiler") would re-encode
      // the PNG; keep the bytes for the check.
      await tapOn(find.byType(Switch), index: 0);
      await tapOn('Send');

      final Event sent;
      try {
        sent = await _eventually<Event>(
          () => _findEvent(appClient, room.id, isImage),
          'synced image in the timeline of user 1',
        );
      } on TestFailure catch (e) {
        // Name the stage the send stalled in; the original message stays.
        throw TestFailure(
          '${e.message}; '
          '${await _imageSendDiagnostics(appClient, appRoom, fileName)}',
        );
      }
      expect(sent.senderId, appClient.userID);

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

  /// Opens the app's own [SendFileDialog] (the dialog every picker path ends
  /// in) over the open chat with [files], since the native file picker cannot
  /// be driven by integration_test. Everything is resolved before the dialog
  /// is shown: its builder runs during tester.pumpAndSettle, and a guarded
  /// tester API (such as the tester.state behind _appClient) called there
  /// conflicts with it.
  Future<void> _openSendFileDialog(Room room, List<XFile> files) async {
    final chatContext = tester.element(find.byKey(Key('chat_input_field')));
    final appRoom = _appClient.getRoomById(room.id)!;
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
  }

  /// CHAT-19: the invite screen. User 1 creates a group, invites user 2 from
  /// the invite screen (lib/pages/invitation_selection) and user 2 sees the
  /// invite. User 2 does not accept, so the invite itself is what is checked.
  Future<void> _inviteScreen() async {
    await _withUser2((user2) async {
      final user2Id = user2.userID!;
      final groupName =
          'METAL InviteScr ${DateTime.now().millisecondsSinceEpoch}';

      await tapOn(FloatingActionButton);
      await tapOn('Create group');
      await enterText(TextField, groupName, index: 0);
      await tapOn('Create');
      await waitFor(Key('chat_input_field'));

      // The invite screen, opened from the chat details: title "Invite
      // contact", a search field, and a tile with an "Invite" button for every
      // result.
      await tapOn(groupName);
      await waitFor('Chat details');
      await scrollUntilVisible('Invite');
      await tapOn('Invite');
      await waitFor('Invite contact');
      await enterText(TextField, user2Id, index: 0);
      final inviteTile = find.widgetWithText(ListTile, user2Id);
      await waitFor(inviteTile);
      final inviteButton = find.descendant(
        of: inviteTile,
        matching: find.text('Invite'),
      );
      expect(inviteButton, findsOneWidget);
      await tapOn(inviteButton);

      // The screen confirms the invite ...
      await waitFor('Contact has been invited to the group');

      // ... user 2 sees a pending invite to the new group ...
      final room = await _eventually<Room>(
        () async =>
            _appClient.rooms.firstWhereOrNull((r) => r.name == groupName),
        'group "$groupName" in the app client',
      );
      final invited = await _eventually<Room>(() async {
        final r = user2.getRoomById(room.id);
        return r != null && r.membership == Membership.invite ? r : null;
      }, 'invite to "$groupName" on user 2');
      expect(invited.membership, Membership.invite);
      expect(
        room.getState(EventTypes.RoomMember, user2Id)?.content['membership'],
        Membership.invite.name,
        reason: 'user 1 must record user 2 as invited, not joined',
      );

      // ... and the invite screen now lists user 2 as invited, and the button
      // is disabled so a second invite cannot be sent.
      final invitedButton = find.descendant(
        of: inviteTile,
        matching: find.widgetWithText(TextButton, 'Invited'),
      );
      await waitFor(invitedButton);
      expect(tester.widget<TextButton>(invitedButton).onPressed, isNull);
    });
  }

  /// CHAT-20: the sticker tab of the reaction picker. Long press a message,
  /// open the custom reaction sheet (the "more reactions" button of the quick
  /// reaction bar), and select its "Stickers" tab. METAL's Synapse users have
  /// no sticker pack, so the tab shows its empty state; a pack, if there ever
  /// is one, must show the pack grid instead.
  Future<void> _stickerTab() async {
    await _withUser2((user2) async {
      final groupName =
          'METAL Sticker ${DateTime.now().millisecondsSinceEpoch}';
      final room = await _createGroupWithUser2(user2, groupName);
      final text = 'METAL sticker ${DateTime.now().microsecondsSinceEpoch}';
      await _sendTextInOpenChat(text);

      await tester.longPress(find.text(text));
      await tester.pumpAndSettle();
      final customReaction = find.byTooltip('Custom reaction');
      if (!await isVisible(customReaction)) {
        // Fallback for layouts where a tap selects the message.
        await tester.tap(find.text(text));
        await tester.pumpAndSettle();
      }
      await waitFor(customReaction);
      // The quick reaction bar scrolls sideways; the button is its last item.
      await tester.ensureVisible(customReaction);
      await tester.pumpAndSettle();
      await tapOn(customReaction);

      // The sheet has an "Emojis" and a "Stickers" tab.
      final emojisTab = find.widgetWithText(Tab, 'Emojis');
      final stickersTab = find.widgetWithText(Tab, 'Stickers');
      await waitFor(stickersTab);
      expect(emojisTab, findsOneWidget);
      expect(stickersTab, findsOneWidget);
      await tapOn(stickersTab);
      await waitFor(StickerPickerDialog);

      final packs = _appClient
          .getRoomById(room.id)!
          .getImagePacks(ImagePackUsage.emoticon);
      if (packs.isEmpty) {
        // No pack configured: the empty state of the tab.
        await waitFor('No emotes found. 😕');
        expect(find.text('Discover'), findsOneWidget);
      } else {
        expect(
          find.descendant(
            of: find.byType(StickerPickerDialog),
            matching: find.byType(GridView),
          ),
          findsWidgets,
        );
      }

      // Close the sheet without reacting. The long press selected the
      // message and closing the sheet keeps it selected, so the input row
      // shows forward/reply buttons until the selection is cleared with the
      // app bar's "Close" button.
      await tapOn(find.byType(CloseButton));
      await _eventually<bool>(
        () async =>
            find.byType(StickerPickerDialog).evaluate().isEmpty ? true : null,
        'the sticker sheet to close',
      );
      await tapOn(find.byTooltip('Close'));
      await waitFor(Key('chat_input_field'));
    });
  }

  /// CHAT-21: the image editor. Open the send dialog with an image, open the
  /// editor from it, rotate the image once, save, send. User 2 receives an
  /// `m.image` whose pixels are the rotated image.
  Future<void> _imageEditor() async {
    await _withUser2((user2) async {
      final groupName = 'METAL Editor ${DateTime.now().millisecondsSinceEpoch}';
      final room = await _createGroupWithUser2(user2, groupName);
      final fileName =
          'metal_edit_${DateTime.now().microsecondsSinceEpoch}.png';

      // A 40x20 image, so a rotation by a quarter turn changes its size to
      // 20x40.
      final source = img.Image(width: 40, height: 20);
      img.fill(source, color: img.ColorRgb8(255, 0, 0));
      img.fillRect(
        source,
        x1: 20,
        y1: 0,
        x2: 39,
        y2: 19,
        color: img.ColorRgb8(0, 0, 255),
      );
      final sourcePng = img.encodePng(source);
      final files = [
        XFile.fromData(
          sourcePng,
          path: fileName,
          name: fileName,
          mimeType: 'image/png',
        ),
      ];
      expect(files.single.name, fileName);

      await _openSendFileDialog(room, files);
      await waitFor('Send image');

      // The edit button on the preview opens the editor. The rotate buttons
      // only appear once the editor has decoded the image.
      await tapOn(find.byTooltip('Edit image'));
      final rotateRight = find.byTooltip('Rotate right');
      await waitFor(rotateRight);
      // A SnackBar can still cover the button for about 4 s, and a tap on it
      // is lost (see _sendTextInOpenChat). Wait until the button is
      // hit-testable.
      await _eventually<bool>(
        () async =>
            rotateRight.hitTestable().evaluate().isNotEmpty ? true : null,
        'the Rotate right button to be hit-testable',
        timeout: const Duration(seconds: 30),
      );
      await tapOn(rotateRight.hitTestable());
      await tapOn(find.byTooltip('Save'));

      // Saving composes the PNG asynchronously, then pops the editor.
      await _eventually<bool>(
        () async => rotateRight.evaluate().isEmpty ? true : null,
        'the image editor to close after saving',
      );
      await tester.pumpAndSettle();
      await waitFor('Send image');

      // Compression (the first switch, the second is "Spoiler") would re-encode
      // the PNG; keep the bytes for the check.
      await tapOn(find.byType(Switch), index: 0);
      await tapOn('Send');

      // The fresh room holds this one image only, so it is found by type,
      // sender and sync status; the body is asserted separately below.
      final appClient = _appClient;
      bool isImage(Event e) =>
          e.type == EventTypes.Message &&
          e.messageType == MessageTypes.Image &&
          e.senderId == appClient.userID &&
          e.status.isSynced;

      final Event sent;
      try {
        sent = await _eventually<Event>(
          () => _findEvent(appClient, room.id, isImage),
          'synced edited image in the timeline of user 1',
        );
      } on TestFailure catch (e) {
        throw TestFailure(
          '${e.message}; '
          '${await _imageSendDiagnostics(appClient, appClient.getRoomById(room.id)!, fileName)}',
        );
      }
      expect(sent.senderId, appClient.userID);
      // An edited image keeps its file name (an empty body was a product bug).
      expect(sent.content['body'], fileName);

      final received = await _eventually<Event>(
        () => _findEvent(user2, room.id, isImage),
        'edited image in the timeline of user 2',
      );
      expect(received.senderId, appClient.userID);
      expect(received.messageType, MessageTypes.Image);
      expect(received.content['body'], fileName);
      expect(received.content['url'], startsWith('mxc://'));

      // The editor re-encodes to PNG and the rotation turned 40x20 into 20x40.
      final downloaded = await received.downloadAndDecryptAttachment();
      final result = img.decodePng(downloaded.bytes);
      expect(result, isNotNull, reason: 'the sent image must be a PNG');
      expect(
        [result!.width, result.height],
        [20, 40],
        reason: 'one rotation by a quarter turn swaps width and height',
      );
    });
  }
}
