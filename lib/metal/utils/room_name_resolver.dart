// SPDX-FileCopyrightText: 2025-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:collection/collection.dart';
import 'package:matrix/matrix.dart';

/// A centralized service for resolving room names from room IDs and aliases.
/// This service provides a unified, optimized approach for room name resolution
/// across the entire app with intelligent caching and multi-tier fallback strategies.
class RoomNameResolver {
  // Static cache for room names to avoid repeated API calls
  static final Map<String, String> _cache = {};

  // Cache for room information (name + avatar)
  static final Map<String, RoomInfo> _roomInfoCache = {};

  // Track ongoing requests to prevent duplicate API calls
  static final Map<String, Future<String?>> _ongoingRequests = {};

  /// Get a room name from cache only (no API calls)
  static String? getCached(String roomId) => _cache[roomId];

  /// Check if a room name is cached
  static bool isCached(String roomId) => _cache.containsKey(roomId);

  /// Clear the cache (useful for testing or memory management)
  static void clearCache() {
    _cache.clear();
    _roomInfoCache.clear();
    _ongoingRequests.clear();
  }

  /// Get cache statistics for debugging
  static Map<String, int> getCacheStats() {
    return {
      'roomNames': _cache.length,
      'roomInfo': _roomInfoCache.length,
      'ongoingRequests': _ongoingRequests.length,
    };
  }

  /// Resolve a room name using a multi-tier approach with intelligent caching.
  /// This is the main method that should be used throughout the app.
  static Future<String> resolveRoomName(
    String roomIdOrAlias,
    Client client, {
    bool useCache = true,
    bool createFriendlyFallback = true,
  }) async {
    // Validate input
    if (roomIdOrAlias.isEmpty) return 'Unknown';

    // Check cache first if enabled
    if (useCache && _cache.containsKey(roomIdOrAlias)) {
      return _cache[roomIdOrAlias]!;
    }

    // Check if there's already an ongoing request for this room
    if (_ongoingRequests.containsKey(roomIdOrAlias)) {
      final result = await _ongoingRequests[roomIdOrAlias];
      return result ?? _createFriendlyFallback(roomIdOrAlias);
    }

    // Create a new request
    final request = _resolveRoomNameInternal(
      roomIdOrAlias,
      client,
      createFriendlyFallback,
    );
    _ongoingRequests[roomIdOrAlias] = request;

    try {
      final result = await request;
      return result ?? _createFriendlyFallback(roomIdOrAlias);
    } finally {
      _ongoingRequests.remove(roomIdOrAlias);
    }
  }

  /// Resolve room information (name + avatar) using a multi-tier approach.
  static Future<RoomInfo?> resolveRoomInfo(
    String roomIdOrAlias,
    Client client, {
    bool useCache = true,
  }) async {
    // Validate input
    if (roomIdOrAlias.isEmpty) return null;

    // Check cache first if enabled
    if (useCache && _roomInfoCache.containsKey(roomIdOrAlias)) {
      return _roomInfoCache[roomIdOrAlias]!;
    }

    try {
      // Tier 1: Check if the room is already known to the client
      final existingRoom =
          client.getRoomById(RoomId(roomIdOrAlias)) ??
          client.getRoomByAlias(RoomAlias(roomIdOrAlias));
      if (existingRoom != null) {
        final roomName = existingRoom.getLocalizedDisplayname();
        final roomInfo = RoomInfo(
          name: roomName,
          avatarUrl: existingRoom.avatar,
          roomId: roomIdOrAlias,
        );

        // Cache both name and info
        _cache[roomIdOrAlias] = roomName;
        _roomInfoCache[roomIdOrAlias] = roomInfo;

        return roomInfo;
      }

      // Tier 2: Try to get room information directly from room state
      try {
        final roomState = await client.getRoomState(RoomId(roomIdOrAlias));
        final nameEvent = roomState.firstWhereOrNull(
          (event) => event.type == EventTypes.RoomName,
        );
        final avatarEvent = roomState.firstWhereOrNull(
          (event) => event.type == EventTypes.RoomAvatar,
        );

        final roomName = nameEvent?.content.tryGet<String>('name');
        final avatarUrl = avatarEvent?.content.tryGet<String>('url');

        if (roomName != null) {
          final roomInfo = RoomInfo(
            name: roomName,
            avatarUrl: avatarUrl != null ? Uri.parse(avatarUrl) : null,
            roomId: roomIdOrAlias,
          );

          // Cache both name and info
          _cache[roomIdOrAlias] = roomName;
          _roomInfoCache[roomIdOrAlias] = roomInfo;

          return roomInfo;
        }
      } catch (e) {
        // Room state access failed, continue to next method
        // This is expected for rooms the user is not in
      }

      // Tier 3: Try queryPublicRooms
      try {
        final serverDomain = roomIdOrAlias.split(':').last;
        final query = await client.queryPublicRooms(
          server: serverDomain,
          filter: PublicRoomQueryFilter(genericSearchTerm: roomIdOrAlias),
          limit: 10,
        );

        // Find the room in the results
        final foundRoom = query.chunk.firstWhereOrNull(
          (chunk) => chunk.roomId == roomIdOrAlias,
        );

        if (foundRoom != null && foundRoom.name != null) {
          final roomInfo = RoomInfo(
            name: foundRoom.name!,
            avatarUrl: foundRoom.avatarUrl,
            roomId: roomIdOrAlias,
            numJoinedMembers: foundRoom.numJoinedMembers,
            topic: foundRoom.topic,
          );

          // Cache both name and info
          _cache[roomIdOrAlias] = foundRoom.name!;
          _roomInfoCache[roomIdOrAlias] = roomInfo;

          return roomInfo;
        }

        // If still not found, try searching without the generic search term
        final broadQuery = await client.queryPublicRooms(
          server: serverDomain,
          limit: 50,
        );

        final broadFoundRoom = broadQuery.chunk.firstWhereOrNull(
          (chunk) => chunk.roomId == roomIdOrAlias,
        );

        if (broadFoundRoom != null && broadFoundRoom.name != null) {
          final roomInfo = RoomInfo(
            name: broadFoundRoom.name!,
            avatarUrl: broadFoundRoom.avatarUrl,
            roomId: roomIdOrAlias,
            numJoinedMembers: broadFoundRoom.numJoinedMembers,
            topic: broadFoundRoom.topic,
          );

          // Cache both name and info
          _cache[roomIdOrAlias] = broadFoundRoom.name!;
          _roomInfoCache[roomIdOrAlias] = roomInfo;

          return roomInfo;
        }
      } catch (e) {
        // queryPublicRooms failed, continue to fallback
      }
    } catch (e) {
      // If all methods fail, return null
    }

    return null;
  }

  /// Internal method for resolving room names with multi-tier approach
  static Future<String?> _resolveRoomNameInternal(
    String roomIdOrAlias,
    Client client,
    bool createFriendlyFallback,
  ) async {
    try {
      // Try to get room info first
      final roomInfo = await resolveRoomInfo(
        roomIdOrAlias,
        client,
        useCache: false,
      );
      if (roomInfo != null) {
        return roomInfo.name;
      }

      // If room info resolution failed, create a friendly fallback if requested
      if (createFriendlyFallback) {
        final friendlyName = _createFriendlyFallback(roomIdOrAlias);
        _cache[roomIdOrAlias] = friendlyName;
        return friendlyName;
      }

      return null;
    } catch (e) {
      // If all methods fail, create a friendly fallback if requested
      if (createFriendlyFallback) {
        final friendlyName = _createFriendlyFallback(roomIdOrAlias);
        _cache[roomIdOrAlias] = friendlyName;
        return friendlyName;
      }
      return null;
    }
  }

  /// Create a user-friendly fallback name from a room ID
  static String _createFriendlyFallback(String roomIdOrAlias) {
    final parts = roomIdOrAlias.split(':');
    if (parts.length == 2) {
      final localpart = parts.first.substring(1); // Remove the sigil
      return 'Room $localpart';
    }
    return 'Unknown Room';
  }

  /// Pre-cache room names for a list of room IDs (useful for batch operations)
  static Future<void> preCacheRoomNames(
    List<String> roomIds,
    Client client,
  ) async {
    final futures = roomIds.map((roomId) => resolveRoomName(roomId, client));
    await Future.wait(futures);
  }

  /// Get room information for a list of room IDs
  static Future<List<RoomInfo>> resolveRoomInfos(
    List<String> roomIds,
    Client client,
  ) async {
    final futures = roomIds.map((roomId) => resolveRoomInfo(roomId, client));
    final results = await Future.wait(futures);
    return results.whereType<RoomInfo>().toList();
  }
}

/// Data class for room information
class RoomInfo {
  final String name;
  final Uri? avatarUrl;
  final String roomId;
  final int? numJoinedMembers;
  final String? topic;

  const RoomInfo({
    required this.name,
    this.avatarUrl,
    required this.roomId,
    this.numJoinedMembers,
    this.topic,
  });

  @override
  String toString() {
    return 'RoomInfo(name: $name, roomId: $roomId, avatarUrl: $avatarUrl)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RoomInfo && other.roomId == roomId;
  }

  @override
  int get hashCode => roomId.hashCode;
}
