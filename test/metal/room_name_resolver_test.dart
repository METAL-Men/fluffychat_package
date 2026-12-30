// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Characterization tests for RoomNameResolver
// (lib/utils/room_name_resolver.dart). Row ids refer to
// docs/testing/metal-test-map.md.
//
// The resolver asks, in order: the client's own rooms, the room's state on
// the server, the server's public-room list. Server answers come from
// FakeMatrixApi.

// The package comes in through the fluffychat dependency.
// ignore_for_file: depend_on_referenced_packages

import 'dart:convert';

import 'package:fluffychat/metal/utils/room_name_resolver.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matrix/matrix.dart';

import '../helpers/fake_client.dart';
import '../helpers/fake_rooms.dart';
import '../helpers/pump_matrix.dart';

const _knownId = '!known:metal.men';
const _otherId = '!elsewhere:metal.men';
const _stateRoute = '/client/v3/rooms/!elsewhere%3Ametal.men/state';
const _publicRoomsRoute = '/client/v3/publicRooms?server=metal.men';

/// The requests the fake server got for [_otherId], in order.
List<String> _asked() => FakeMatrixApi.calledEndpoints.keys
    .where((k) => k == _stateRoute || k == _publicRoomsRoute)
    .toList();

Map<String, Object?> _publicRooms(List<Map<String, Object?>> chunk) => {
  'chunk': chunk,
  'total_room_count_estimate': chunk.length,
};

Map<String, Object?> _publicRoom(String id, String name) => {
  'room_id': id,
  'name': name,
  'num_joined_members': 12,
  'world_readable': false,
  'guest_can_join': false,
  'topic': 'An invented topic',
};

void main() {
  late Client client;

  setUp(() async {
    RoomNameResolver.clearCache();
    client = await fakeLoggedInClient();
  });

  tearDown(() async {
    RoomNameResolver.clearCache();
    await client.dispose(closeDatabase: true);
  });

  group('CHAT-3', () {
    testWidgets('a room the member is in gives its name, with no request', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      await syncJoinedRoom(tester, client, _knownId, name: 'Iron Circle');
      final before = FakeMatrixApi.calledEndpoints.length;

      final name = await tester.runAsync(
        () => RoomNameResolver.resolveRoomName(_knownId, client),
      );

      expect(name, 'Iron Circle');
      expect(FakeMatrixApi.calledEndpoints.length, before);
      expect(RoomNameResolver.isCached(_knownId), isTrue);
      expect(RoomNameResolver.getCached(_knownId), 'Iron Circle');
    });

    test('a room found by alias gives its name', () async {
      final room = client.getRoomByAlias(RoomAlias(fakeRoomAlias))!;

      expect(
        await RoomNameResolver.resolveRoomName(fakeRoomAlias, client),
        room.getLocalizedDisplayname(),
      );
    });

    test('an unknown id gives "Room <localpart>"', () async {
      expect(
        await RoomNameResolver.resolveRoomName('!nowhere:metal.men', client),
        'Room nowhere',
      );
      expect(
        await RoomNameResolver.resolveRoomName('#lost-alias:metal.men', client),
        'Room lost-alias',
      );
    });

    test('the fallback for other shapes of input', () async {
      expect(await RoomNameResolver.resolveRoomName('', client), 'Unknown');
      expect(
        await RoomNameResolver.resolveRoomName('no-colon', client),
        'Unknown Room',
      );
      // A server name with a port has two colons.
      expect(
        await RoomNameResolver.resolveRoomName('!abc:metal.men:8448', client),
        'Unknown Room',
      );
    });

    test('with createFriendlyFallback off, an unknown id still gives the '
        'fallback, but it is not cached', () async {
      expect(
        await RoomNameResolver.resolveRoomName(
          '!nowhere:metal.men',
          client,
          createFriendlyFallback: false,
        ),
        'Room nowhere',
      );
      expect(RoomNameResolver.isCached('!nowhere:metal.men'), isFalse);
    });

    test('clearCache() resets isCached', () async {
      await RoomNameResolver.resolveRoomName(fakeRoomId, client);
      await RoomNameResolver.resolveRoomName('!nowhere:metal.men', client);
      expect(RoomNameResolver.isCached(fakeRoomId), isTrue);
      // Today the fallback name is cached too.
      expect(RoomNameResolver.isCached('!nowhere:metal.men'), isTrue);
      expect(RoomNameResolver.getCacheStats(), {
        'roomNames': 2,
        'roomInfo': 1,
        'ongoingRequests': 0,
      });

      RoomNameResolver.clearCache();

      expect(RoomNameResolver.isCached(fakeRoomId), isFalse);
      expect(RoomNameResolver.isCached('!nowhere:metal.men'), isFalse);
      expect(RoomNameResolver.getCached(fakeRoomId), isNull);
      expect(RoomNameResolver.getCacheStats(), {
        'roomNames': 0,
        'roomInfo': 0,
        'ongoingRequests': 0,
      });
    });

    test('a cached name is returned without asking again', () async {
      FakeMatrixApi.currentApi!.api['GET']![_stateRoute] = (_) => [
        fakeEvent(EventTypes.RoomName, {'name': 'Forge Group'}, stateKey: ''),
      ];
      await RoomNameResolver.resolveRoomName(_otherId, client);
      final asked = FakeMatrixApi.calledEndpoints[_stateRoute]!.length;

      expect(
        await RoomNameResolver.resolveRoomName(_otherId, client),
        'Forge Group',
      );
      expect(FakeMatrixApi.calledEndpoints[_stateRoute]!.length, asked);
    });
  });

  group('CHAT-4 a room the member is not in', () {
    test('is named from its room state when the server gives it', () async {
      FakeMatrixApi.currentApi!.api['GET']![_stateRoute] = (_) => [
        fakeEvent(EventTypes.RoomName, {'name': 'Forge Group'}, stateKey: ''),
        fakeEvent(EventTypes.RoomAvatar, {
          'url': 'mxc://metal.men/forge',
        }, stateKey: ''),
      ];

      final info = await RoomNameResolver.resolveRoomInfo(_otherId, client);

      expect(info!.name, 'Forge Group');
      expect(info.avatarUrl, Uri.parse('mxc://metal.men/forge'));
      expect(info.roomId, _otherId);
      // The public-room list was not needed.
      expect(_asked(), [_stateRoute]);
    });

    test(
      'falls back to the public-room list when the state is refused',
      () async {
        // No state route: the fake server refuses, as a real one does for a
        // room the member is not in.
        FakeMatrixApi.currentApi!.api['POST']![_publicRoomsRoute] = (_) =>
            _publicRooms([
              _publicRoom('!another:metal.men', 'Another Group'),
              _publicRoom(_otherId, 'Forge Group'),
            ]);

        final info = await RoomNameResolver.resolveRoomInfo(_otherId, client);

        expect(_asked(), [_stateRoute, _publicRoomsRoute]);
        expect(info!.name, 'Forge Group');
        expect(info.numJoinedMembers, 12);
        expect(info.topic, 'An invented topic');
        expect(
          await RoomNameResolver.resolveRoomName(_otherId, client),
          'Forge Group',
        );
      },
    );

    test(
      'falls back to the public-room list when the state has no name',
      () async {
        FakeMatrixApi.currentApi!.api['GET']![_stateRoute] = (_) => [
          fakeEvent(EventTypes.RoomTopic, {
            'topic': 'No name here',
          }, stateKey: ''),
        ];
        FakeMatrixApi.currentApi!.api['POST']![_publicRoomsRoute] = (_) =>
            _publicRooms([_publicRoom(_otherId, 'Forge Group')]);

        expect(
          await RoomNameResolver.resolveRoomName(_otherId, client),
          'Forge Group',
        );
        expect(_asked(), [_stateRoute, _publicRoomsRoute]);
      },
    );

    test('searches the list by the room id first, then asks for the whole '
        'list', () async {
      final bodies = <Object?>[];
      FakeMatrixApi.currentApi!.api['POST']![_publicRoomsRoute] = (body) {
        bodies.add(body);
        return bodies.length == 1
            ? _publicRooms([])
            : _publicRooms([_publicRoom(_otherId, 'Forge Group')]);
      };

      expect(
        await RoomNameResolver.resolveRoomName(_otherId, client),
        'Forge Group',
      );
      expect(bodies.map((body) => jsonDecode(body as String)), [
        {
          'limit': 10,
          'filter': {'generic_search_term': '!elsewhere:metal.men'},
        },
        {'limit': 50},
      ]);
    });

    test('found nowhere, it is "Room <localpart>"', () async {
      FakeMatrixApi.currentApi!.api['POST']![_publicRoomsRoute] = (_) =>
          _publicRooms([_publicRoom('!another:metal.men', 'Another Group')]);

      expect(await RoomNameResolver.resolveRoomInfo(_otherId, client), isNull);
      expect(
        await RoomNameResolver.resolveRoomName(_otherId, client),
        'Room elsewhere',
      );
    });
  });
}
