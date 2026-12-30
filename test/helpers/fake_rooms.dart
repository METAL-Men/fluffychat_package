// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Test harness: puts rooms and events into a fake client, the way a sync from
// the server would.

// The package comes in through the fluffychat dependency.
// ignore_for_file: depend_on_referenced_packages

import 'package:flutter_test/flutter_test.dart';
import 'package:matrix/matrix.dart';

import 'fake_client.dart';

var _eventCounter = 0;

/// The JSON of one room event, as a sync carries it.
///
/// Give [stateKey] for a state event (`''` for room-wide state such as the
/// room name). [id] defaults to a fresh `$fake<n>:metal.men`.
Map<String, Object?> fakeEvent(
  String type,
  Map<String, Object?> content, {
  String sender = '@ada:metal.men',
  String? id,
  String? stateKey,
  DateTime? at,
  Map<String, Object?>? unsigned,
}) => {
  'type': type,
  'content': content,
  'sender': sender,
  'event_id': id ?? '\$fake${_eventCounter++}:metal.men',
  'origin_server_ts':
      (at ?? DateTime(2026, 3, 14, 9, 30)).millisecondsSinceEpoch,
  'state_key': ?stateKey,
  'unsigned': ?unsigned,
};

/// A plain text message event.
Map<String, Object?> fakeTextMessage(
  String body, {
  String sender = '@ada:metal.men',
  String? id,
  DateTime? at,
  String? formattedBody,
}) => fakeEvent(
  EventTypes.Message,
  {
    'msgtype': MessageTypes.Text,
    'body': body,
    if (formattedBody != null) ...{
      'format': 'org.matrix.custom.html',
      'formatted_body': formattedBody,
    },
  },
  sender: sender,
  id: id,
  at: at,
);

/// A membership event for [userId].
Map<String, Object?> fakeMemberEvent(
  String userId, {
  String membership = 'join',
  String? displayName,
  String? sender,
  String? id,
  DateTime? at,
}) => fakeEvent(
  EventTypes.RoomMember,
  {'membership': membership, 'displayname': ?displayName},
  sender: sender ?? userId,
  stateKey: userId,
  id: id,
  at: at,
);

/// Feeds the client a sync in which it has joined [roomId], and returns the
/// room, fully loaded (`postLoad`).
///
/// [name] becomes the room's `m.room.name`. [state] and [timeline] are event
/// JSON from [fakeEvent] and friends; the last timeline event becomes the
/// room's `lastEvent`. Calling it again for the same room adds to it, as
/// further syncs do.
///
/// The work is done outside the fake clock, so this is safe in `testWidgets`.
Future<Room> syncJoinedRoom(
  WidgetTester tester,
  Client client,
  String roomId, {
  String? name,
  List<Map<String, Object?>> state = const [],
  List<Map<String, Object?>> timeline = const [],
  int notificationCount = 0,
  int highlightCount = 0,
  bool markedUnread = false,
}) async {
  final update = SyncUpdate.fromJson({
    'next_batch': 'fake_rooms_${_eventCounter++}',
    'rooms': {
      'join': {
        roomId: {
          'state': {
            'events': [
              fakeMemberEvent(fakeUserId),
              if (name != null)
                fakeEvent(EventTypes.RoomName, {'name': name}, stateKey: ''),
              ...state,
            ],
          },
          'timeline': {'events': timeline},
          'unread_notifications': {
            'notification_count': notificationCount,
            'highlight_count': highlightCount,
          },
          if (markedUnread)
            'account_data': {
              'events': [
                {
                  'type': 'm.marked_unread',
                  'content': {'unread': true},
                },
              ],
            },
        },
      },
    },
  });
  await tester.runAsync(() async {
    await client.handleSync(update);
    await client.getRoomById(RoomId(roomId))!.postLoad();
  });
  return client.getRoomById(RoomId(roomId))!;
}

/// Feeds the client a sync in which it has been invited to [roomId], and
/// returns the room.
Future<Room> syncInvitedRoom(
  WidgetTester tester,
  Client client,
  String roomId, {
  String? name,
  String inviter = '@ada:metal.men',
}) async {
  final update = SyncUpdate.fromJson({
    'next_batch': 'fake_rooms_${_eventCounter++}',
    'rooms': {
      'invite': {
        roomId: {
          'invite_state': {
            'events': [
              fakeMemberEvent(
                fakeUserId,
                membership: 'invite',
                sender: inviter,
              ),
              if (name != null)
                fakeEvent(EventTypes.RoomName, {'name': name}, stateKey: ''),
            ],
          },
        },
      },
    },
  });
  await tester.runAsync(() => client.handleSync(update));
  return client.getRoomById(RoomId(roomId))!;
}
