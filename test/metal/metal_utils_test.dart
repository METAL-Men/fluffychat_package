// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Characterization tests for METAL's helpers: MetalUtils, showMatrixDialog
// and MetalColors. They pin today's behaviour so the FluffyChat upgrade cannot
// change it unnoticed. Row ids (NAV-n, CHAT-n) refer to
// docs/testing/metal-test-map.md.

// matrix comes in through the fluffychat dependency.
// ignore_for_file: depend_on_referenced_packages

import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/metal/config/metal_colors.dart';
import 'package:fluffychat/metal/utils/metal_utils.dart';
import 'package:fluffychat/metal/utils/show_matrix_dialog.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

import '../helpers/fake_client.dart';
import '../helpers/pump_matrix.dart';

/// A room that is not in the client's room list, with an optional
/// m.room.canonical_alias state event.
Room roomWith(
  Client client,
  String id, {
  String? alias,
  List<String>? altAliases,
}) {
  final room = Room(id: RoomId(id), client: client);
  if (alias != null || altAliases != null) {
    // ignore: invalid_use_of_internal_member
    room.setState(
      StrippedStateEvent(
        type: EventTypes.RoomCanonicalAlias,
        senderId: const UserId(fakeUserId),
        stateKey: '',
        content: {'alias': ?alias, 'alt_aliases': ?altAliases},
      ),
    );
  }
  return room;
}

Map<String, Object?> memberEvent(
  String roomId,
  String userId,
  String displayName, {
  String membership = 'join',
}) => {
  'type': EventTypes.RoomMember,
  'room_id': roomId,
  'sender': userId,
  'state_key': userId,
  'event_id': '\$member_${userId.hashCode}_$membership',
  'origin_server_ts': 1432735824653,
  'content': {'membership': membership, 'displayname': displayName},
};

void main() {
  group('timeline', () {
    test('CHAT-1 events hidden from the timeline', () {
      expect(MetalUtils.getListOfEventsToHide(), [
        EventTypes.RoomAvatar,
        EventTypes.RoomCanonicalAlias,
        EventTypes.RoomJoinRules,
        EventTypes.GuestAccess,
        EventTypes.RoomMember,
        EventTypes.RoomName,
        EventTypes.RoomPowerLevels,
        EventTypes.RoomTopic,
        EventTypes.RoomCreate,
        EventTypes.HistoryVisibility,
      ]);
    });

    test('CHAT-1 the hidden types, as the strings Matrix sends', () {
      expect(MetalUtils.getListOfEventsToHide(), [
        'm.room.avatar',
        'm.room.canonical_alias',
        'm.room.join_rules',
        'm.room.guest_access',
        'm.room.member',
        'm.room.name',
        'm.room.power_levels',
        'm.room.topic',
        'm.room.create',
        'm.room.history_visibility',
      ]);
    });
  });

  group('room locations', () {
    late Client client;

    setUp(() async => client = await fakeLoggedInClient());
    tearDown(() => client.dispose(closeDatabase: true));

    test('NAV-3 getRoomPathId: the canonical alias wins', () {
      final room = roomWith(
        client,
        '!AbCdEf:metal.men',
        alias: '#general:metal.men',
        altAliases: ['#alt:metal.men'],
      );

      expect(MetalUtils.getRoomPathId(room), '#general:metal.men');
    });

    test('NAV-3 getRoomPathId: else the first alt alias', () {
      final room = roomWith(
        client,
        '!AbCdEf:metal.men',
        altAliases: ['#first:metal.men', '#second:metal.men'],
      );

      expect(MetalUtils.getRoomPathId(room), '#first:metal.men');
    });

    test('NAV-3 getRoomPathId: else the room id', () {
      expect(
        MetalUtils.getRoomPathId(roomWith(client, '!AbCdEf:metal.men')),
        '!AbCdEf:metal.men',
      );
      // An alias event with nothing in it counts as no alias.
      expect(
        MetalUtils.getRoomPathId(
          roomWith(client, '!AbCdEf:metal.men', altAliases: []),
        ),
        '!AbCdEf:metal.men',
      );
    });

    test('NAV-3 roomSubLocation addresses the room by id, alias or not', () {
      final plain = roomWith(client, '!AbCdEf:metal.men');
      final aliased = roomWith(
        client,
        '!AbCdEf:metal.men',
        alias: '#general:metal.men',
      );

      expect(
        MetalUtils.roomSubLocation(plain, 'details'),
        '/rooms/${Uri.encodeComponent(plain.id)}/details',
      );
      expect(
        MetalUtils.roomSubLocation(aliased, 'details'),
        '/rooms/${Uri.encodeComponent(aliased.id)}/details',
      );
      // The same thing as literals.
      expect(
        MetalUtils.roomSubLocation(aliased, 'details'),
        '/rooms/!AbCdEf%3Ametal.men/details',
      );
      expect(
        MetalUtils.roomSubLocation(aliased, 'details/members'),
        '/rooms/!AbCdEf%3Ametal.men/details/members',
      );
      expect(
        MetalUtils.roomSubLocation(aliased, 'invite'),
        '/rooms/!AbCdEf%3Ametal.men/invite',
      );
    });

    // test/room_routing_test.dart pins the URL shape with a stand-in for
    // roomLocation(); these run the real function over real rooms.
    test('NAV-2 roomLocation is a child path of /rooms, never a fragment', () {
      final aliased = roomWith(
        client,
        '!AbCdEf:metal.men',
        alias: '#general:metal.men',
      );
      final altOnly = roomWith(
        client,
        '!AbCdEf:metal.men',
        altAliases: ['#alt:metal.men'],
      );
      final plain = roomWith(client, '!AbCdEf:metal.men');

      expect(MetalUtils.roomLocation(aliased), '/rooms/general%3Ametal.men');
      expect(MetalUtils.roomLocation(altOnly), '/rooms/alt%3Ametal.men');
      expect(MetalUtils.roomLocation(plain), '/rooms/!AbCdEf%3Ametal.men');
    });

    test('NAV-2 a room location leads back to the same room', () {
      for (final room in [
        roomWith(client, '!AbCdEf:metal.men', alias: '#general:metal.men'),
        roomWith(client, '!AbCdEf:metal.men'),
      ]) {
        final segment = Uri.parse(
          MetalUtils.roomLocation(room),
        ).pathSegments.last;

        expect(
          MetalUtils.roomIdFromPath(segment),
          MetalUtils.getRoomPathId(room),
        );
      }
    });
  });

  group('getRoomByIdOrAlias', () {
    testWidgets('NAV-4 finds a room by id, then by canonical alias', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      final context = await pumpMatrix(tester, [client]);

      final byId = MetalUtils.getRoomByIdOrAlias(context, fakeRoomId);
      final byAlias = MetalUtils.getRoomByIdOrAlias(context, fakeRoomAlias);

      expect(byId, isNotNull);
      expect(byId!.id, fakeRoomId);
      expect(byAlias, same(byId));
      expect(MetalUtils.getRoomByIdOrAlias(context, '!nope:metal.men'), isNull);
      expect(MetalUtils.getRoomByIdOrAlias(context, '#nope:metal.men'), isNull);
    });
  });

  group('showMatrixDialog', () {
    testWidgets('NAV-12 the dialog gets a working Matrix.of(context)', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      final context = await pumpMatrix(tester, [client]);
      final outer = Matrix.of(context);

      MatrixState? inner;
      final result = showMatrixDialog<String>(
        context: context,
        builder: (dialogContext) {
          inner = Matrix.of(dialogContext);
          return TextButton(
            onPressed: () => Navigator.of(dialogContext).pop('closed'),
            child: const Text('inside the dialog'),
          );
        },
      );
      await tester.pumpAndSettle();

      expect(find.text('inside the dialog'), findsOneWidget);
      expect(inner, isNotNull);
      expect(inner!.client, same(client));
      expect(inner!.widget.clients, same(outer.widget.clients));
      expect(inner!.store, same(outer.store));

      await tester.tap(find.text('inside the dialog'));
      await tester.pumpAndSettle();

      expect(await result, 'closed');
      expect(find.text('inside the dialog'), findsNothing);
    });

    testWidgets('NAV-12 a plain showDialog has no Matrix above it', (
      tester,
    ) async {
      // Why the helper exists: a dialog is built under the root navigator,
      // which sits above the Matrix widget.
      final client = await pumpLoggedInClient(tester);
      final context = await pumpMatrix(tester, [client]);

      Object? error;
      showDialog<void>(
        context: context,
        builder: (dialogContext) {
          try {
            Matrix.of(dialogContext);
          } catch (e) {
            error = e;
          }
          return const Text('plain dialog');
        },
      );
      await tester.pumpAndSettle();

      expect(find.text('plain dialog'), findsOneWidget);
      expect(error, isNotNull);
    });
  });

  group('getUniqueSortedMembers', () {
    final avatar = Uri.parse('mxc://metal.men/avatar');

    test('NAV-17 drops duplicates and puts members with an avatar first', () {
      final result = MetalUtils.getUniqueSortedMembers(
        SearchUserDirectoryResponse(
          limited: true,
          results: [
            Profile(
              userId: const UserId('@plain1:metal.men'),
              displayName: 'Plain One',
            ),
            Profile(userId: const UserId('@pic1:metal.men'), avatarUrl: avatar),
            Profile(
              userId: const UserId('@plain1:metal.men'),
              displayName: 'Plain One',
            ),
            Profile(userId: const UserId('@plain2:metal.men')),
            Profile(userId: const UserId('@pic2:metal.men'), avatarUrl: avatar),
            Profile(userId: const UserId('@pic1:metal.men'), avatarUrl: avatar),
          ],
        ),
      )!;

      expect(result.results.map((profile) => profile.userId), [
        '@pic1:metal.men',
        '@pic2:metal.men',
        '@plain1:metal.men',
        '@plain2:metal.men',
      ]);
      expect(result.limited, isTrue);
    });

    test('NAV-17 a member listed with and without an avatar is kept once, '
        'as the entry with the avatar', () {
      final result = MetalUtils.getUniqueSortedMembers(
        SearchUserDirectoryResponse(
          limited: false,
          results: [
            Profile(userId: const UserId('@bob:metal.men')),
            Profile(userId: const UserId('@bob:metal.men'), avatarUrl: avatar),
          ],
        ),
      )!;

      expect(result.results, hasLength(1));
      expect(result.results.single.userId, '@bob:metal.men');
      expect(result.results.single.avatarUrl, avatar);
      expect(result.limited, isFalse);
    });

    test('NAV-17 null and empty results pass through', () {
      final empty = SearchUserDirectoryResponse(limited: false, results: []);

      expect(MetalUtils.getUniqueSortedMembers(null), isNull);
      expect(MetalUtils.getUniqueSortedMembers(empty), same(empty));
    });
  });

  group('getMentionSuggestions', () {
    const roomId = '!mentions:metal.men';
    const membersEndpoint = '/client/v3/rooms/!mentions%3Ametal.men/members';

    late Client client;
    late Room room;

    int memberListRequests() =>
        FakeMatrixApi.calledEndpoints[membersEndpoint]?.length ?? 0;

    Future<List<String?>> mxidsFor(String search) async => [
      for (final suggestion in await MetalUtils.getMentionSuggestions(
        room,
        search,
      ))
        suggestion['mxid'],
    ];

    setUp(() async {
      client = await fakeLoggedInClient();
      // The server's full member list. Zed and Gone are not in the sync
      // below: with lazy loading only recent speakers are.
      FakeMatrixApi.currentApi!.api['GET']![membersEndpoint] = (_) => {
        'chunk': [
          memberEvent(roomId, '@jdoe:metal.men', 'John Smith'),
          memberEvent(roomId, '@quiet.one:metal.men', 'Zed'),
          memberEvent(
            roomId,
            '@gone:metal.men',
            'Gone Guy',
            membership: 'leave',
          ),
        ],
      };
      await client.handleSync(
        SyncUpdate.fromJson({
          'next_batch': 'mentions_1',
          'rooms': {
            'join': {
              roomId: {
                'state': {
                  'events': [
                    memberEvent(roomId, '@jdoe:metal.men', 'John Smith'),
                  ],
                },
              },
            },
          },
        }),
      );
      room = client.getRoomById(RoomId(roomId))!;
      // An open chat has its full state loaded; only then does the SDK keep
      // member events from a sync in memory.
      await room.postLoad();
    });

    tearDown(() => client.dispose(closeDatabase: true));

    test('CHAT-9 matches display name, slug and localpart', () async {
      // The input bar lower-cases the search before it gets here.
      expect(await mxidsFor('john smi'), ['@jdoe:metal.men']);
      expect(await mxidsFor('john-smi'), ['@jdoe:metal.men']);
      expect(await mxidsFor('jdoe'), ['@jdoe:metal.men']);
      expect(await mxidsFor('nobody'), isEmpty);
    });

    test(
      'CHAT-9 a suggestion carries the fields the input bar reads',
      () async {
        final suggestions = await MetalUtils.getMentionSuggestions(
          room,
          'jdoe',
        );

        expect(suggestions, [
          {
            'type': 'user',
            'mxid': '@jdoe:metal.men',
            'mention': room
                .unsafeGetUserFromMemoryOrFallback(
                  const UserId('@jdoe:metal.men'),
                )
                .mention,
            'displayname': 'John Smith',
            'avatar_url': null,
          },
        ]);
      },
    );

    test('CHAT-9 the full member list is fetched once per room, so members '
        'who have not spoken can be mentioned', () async {
      expect(memberListRequests(), 0);

      expect(await mxidsFor('zed'), ['@quiet.one:metal.men']);
      expect(await mxidsFor('quiet'), ['@quiet.one:metal.men']);
      expect(await mxidsFor('john'), ['@jdoe:metal.men']);
      expect(
        await mxidsFor(''),
        unorderedEquals(['@jdoe:metal.men', '@quiet.one:metal.men']),
      );

      expect(memberListRequests(), 1);
    });

    test('CHAT-9 members who left are not suggested', () async {
      expect(await mxidsFor('gone'), isEmpty);
    });

    test('CHAT-9 refreshes when membership changes, without asking the '
        'server again', () async {
      expect(await mxidsFor('newton'), isEmpty);
      expect(memberListRequests(), 1);

      await client.handleSync(
        SyncUpdate.fromJson({
          'next_batch': 'mentions_2',
          'rooms': {
            'join': {
              roomId: {
                'timeline': {
                  'events': [
                    memberEvent(roomId, '@newton:metal.men', 'Newton'),
                    memberEvent(
                      roomId,
                      '@jdoe:metal.men',
                      'John Smith',
                      membership: 'leave',
                    ),
                  ],
                },
              },
            },
          },
        }),
      );

      expect(await mxidsFor('newton'), ['@newton:metal.men']);
      expect(await mxidsFor('john'), isEmpty);
      expect(memberListRequests(), 1);
    });
  });

  group('MetalColors', () {
    test('CHAT-24 primary is the fork\'s primary colour', () {
      expect(MetalColors.primary, const Color(0xFFC61130));
      expect(MetalColors.primary, AppConfig.primaryColor);
    });

    test('CHAT-24 message bubble colours', () {
      expect(MetalColors.ownColor, const Color(0xFF0D0E10));
      expect(MetalColors.onOwnColor, const Color(0xFFF8FAF9));
      expect(MetalColors.theirsColor, const Color(0xFF323232));
      expect(MetalColors.onTheirsColor, const Color(0xFFF8FAF9));
      expect(MetalColors.link, const Color(0xFF818284));
    });

    test('CHAT-24 the rest of the palette', () {
      expect(MetalColors.white, const Color(0xFFFFFFFF));
      expect(MetalColors.grey1, const Color(0xFF333333));
      expect(MetalColors.grey2, const Color(0xFF828282));
      expect(MetalColors.grey3, const Color(0xFF333333));
      expect(MetalColors.grey4, const Color(0xFFBDBDBD));
      expect(MetalColors.grey5, const Color(0xFFE0E0E0));
      expect(MetalColors.grey6, const Color(0xFF191919));
      expect(MetalColors.goldDim, const Color(0xFFB17628));
    });
  });
}
