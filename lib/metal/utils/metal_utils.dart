// SPDX-FileCopyrightText: 2025-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:fluffychat/metal/models/metal_member.dart';
import 'package:fluffychat/utils/url_launcher.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:slugify/slugify.dart';

const _mentionMemberships = [
  Membership.join,
  Membership.invite,
  Membership.knock,
];

class MetalUtils {
  static SearchUserDirectoryResponse? getUniqueSortedMembers(
    SearchUserDirectoryResponse? userSearchResult,
  ) {
    if (userSearchResult == null || userSearchResult.results.isEmpty) {
      return userSearchResult;
    }

    final uniqueUserSearchResult = SearchUserDirectoryResponse(
      limited: userSearchResult.limited,
      results: [],
    );

    userSearchResult.results.sort((a, b) {
      final aHasAvatar = a.avatarUrl != null;
      final bHasAvatar = b.avatarUrl != null;
      return aHasAvatar && !bHasAvatar
          ? -1
          : (!aHasAvatar && bHasAvatar ? 1 : 0);
    });

    for (final user in userSearchResult.results) {
      if (uniqueUserSearchResult.results
          .where((element) => element.userId == user.userId)
          .isEmpty) {
        uniqueUserSearchResult.results.add(user);
      }
    }

    return uniqueUserSearchResult;
  }

  static List<String> getListOfEventsToHide() {
    final eventsToHide = <String>[];
    eventsToHide.addAll([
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

    return eventsToHide;
  }

  static Material getMemberInfoAsListofTiles(
    BuildContext context,
    MetalMember? metalMember,
  ) {
    if (metalMember == null) return Material();

    final address = <String>[];
    if (metalMember.city.isNotEmpty) address.add(metalMember.city);
    if (metalMember.state.isNotEmpty) address.add(metalMember.state);
    if (metalMember.country.isNotEmpty) address.add(metalMember.country);

    return Material(
      color: Colors.transparent,
      child: Column(
        children: [
          if (metalMember.shortBio.isNotEmpty) ...[
            ListTile(
              leading: const Icon(Icons.comment_outlined),
              title: const Text('Short Bio'),
              subtitle: Text(metalMember.shortBio),
              subtitleTextStyle: Theme.of(context).textTheme.labelMedium,
            ),
            Divider(color: Theme.of(context).dividerColor),
          ],
          if (metalMember.interest.isNotEmpty) ...[
            ListTile(
              leading: const Icon(Icons.favorite_border_outlined),
              title: const Text('Interest'),
              subtitle: Text(metalMember.interest),
              subtitleTextStyle: Theme.of(context).textTheme.labelMedium,
            ),
            Divider(color: Theme.of(context).dividerColor),
          ],
          if (metalMember.email.isNotEmpty) ...[
            ListTile(
              leading: const Icon(Icons.mail_outline),
              title: Text(metalMember.email),
              onTap: () => UrlLauncher(
                context,
                'mailto:${metalMember.email}',
              ).launchUrl(),
            ),
            Divider(color: Theme.of(context).dividerColor),
          ],
          if (metalMember.phone.isNotEmpty) ...[
            ListTile(
              leading: const Icon(Icons.phone_outlined),
              title: Text(metalMember.phone),
              onTap: () =>
                  UrlLauncher(context, 'tel:${metalMember.phone}').launchUrl(),
            ),
            Divider(color: Theme.of(context).dividerColor),
          ],
          if (metalMember.linkedin.isNotEmpty) ...[
            ListTile(
              leading: const Icon(Icons.link),
              title: const Text('LinkedIn'),
              subtitle: Text(metalMember.linkedin),
              subtitleTextStyle: Theme.of(context).textTheme.labelMedium,
              onTap: () =>
                  UrlLauncher(context, metalMember.linkedin).launchUrl(),
            ),
            Divider(color: Theme.of(context).dividerColor),
          ],
          if (address.isNotEmpty) ...[
            ListTile(
              leading: const Icon(Icons.location_pin),
              title: const Text('Location'),
              subtitle: Text(address.join(', ')),
              subtitleTextStyle: Theme.of(context).textTheme.labelMedium,
            ),
            Divider(color: Theme.of(context).dividerColor),
          ],
        ],
      ),
    );
  }

  static Room? getRoomByIdOrAlias(BuildContext context, String idOrAlias) {
    final client = Matrix.of(context).client;
    return client.getRoomById(RoomId(idOrAlias)) ??
        client.getRoomByAlias(RoomAlias(idOrAlias));
  }

  /// The canonical router location for [room]'s chat page.
  ///
  /// Always a *child* path of `/rooms`, never the `/rooms#alias` fragment form.
  /// The fragment form made the chat render as the `/rooms` page itself, so the
  /// GoRouter page stack held a single entry with no chat list beneath it and
  /// every back affordance — the app bar button, the iOS swipe gesture, the
  /// Android system back — had nothing to pop.
  ///
  /// A `#` cannot survive inside a path segment: GoRouter re-serializes a
  /// matched location from its decoded path, so `/rooms/%23a%3Ab` is rewritten
  /// to `/rooms/#a:b` and re-parses as path `/rooms/` plus fragment `a:b`. So
  /// the alias travels without its sigil (`/rooms/a:b`) and [roomIdFromPath]
  /// puts the `#` back when the route reads it. `:` round-trips unchanged.
  ///
  /// Rooms without an alias keep the plain `/rooms/<id>` form.
  static String roomLocation(Room room) {
    final pathId = getRoomPathId(room);
    final segment = pathId.startsWith('#') ? pathId.substring(1) : pathId;
    return '/rooms/${Uri.encodeComponent(segment)}';
  }

  /// Restores the sigil that [roomLocation] strips from a canonical alias.
  ///
  /// Matrix room ids always start with `!` and aliases with `#`, so a segment
  /// carrying neither is an alias that lost its `#` to the path encoding.
  /// Apply this to every `:roomid` path parameter before resolving a room.
  static String roomIdFromPath(String segment) {
    if (segment.isEmpty || segment.startsWith('!') || segment.startsWith('#')) {
      return segment;
    }
    return '#$segment';
  }

  /// The router location for a sub-page of [room] — `details`, `invite`,
  /// `details/members` and so on.
  ///
  /// Always addresses the room by id. A fragment cannot carry a child path, and
  /// an alias in a path segment collapses on reload: `/rooms/#a:b/details`
  /// re-parses as path `/rooms/` with fragment `a:b/details`, which resolves to
  /// a room that does not exist. See [roomLocation].
  static String roomSubLocation(Room room, String subPath) =>
      '/rooms/${Uri.encodeComponent(room.id)}/$subPath';

  static String getRoomPathId(Room room) {
    if (room.canonicalAlias.isNotEmpty) {
      return room.canonicalAlias;
    }
    final state = room.getState(EventTypes.RoomCanonicalAlias);
    final altAliases = state?.content['alt_aliases'];
    if (altAliases is List && altAliases.isNotEmpty) {
      return altAliases.first as String;
    }
    return room.id;
  }

  static _MentionIndex? _mentionIndex;

  /// The `@mention` autocomplete suggestions in [room] for [search].
  ///
  /// This is called on every keystroke, so it must never hit the database or
  /// the server: the full member list is requested at most once per room and
  /// the search keys of every member are pre-computed and cached. Only the
  /// most recently used room is kept, since only one chat is open at a time.
  static Future<List<Map<String, String?>>> getMentionSuggestions(
    Room room,
    String search, {
    int limit = 30,
  }) {
    var index = _mentionIndex;
    if (index == null || !identical(index.room, room)) {
      index?.dispose();
      index = _mentionIndex = _MentionIndex(room);
    }
    return index.suggestions(search, limit);
  }
}

/// Caches the participants of a single room, along with a one-entry memo of the
/// last search, so that repeated keystrokes only cost a substring scan.
class _MentionIndex {
  final Room room;

  final Map<String, _MentionCandidate> _byMxid = {};
  List<_MentionCandidate>? _candidates;

  Future<void>? _load;
  bool _loaded = false;

  String? _memoSearch;
  int? _memoLimit;
  List<Map<String, String?>>? _memoSuggestions;

  late final StreamSubscription<Object?> _memberSubscription;

  _MentionIndex(this.room) {
    _memberSubscription = room.client.onRoomState.stream
        .where(
          (update) =>
              update.roomId == room.id &&
              update.state.type == EventTypes.RoomMember,
        )
        .listen((_) => _invalidate());
  }

  void dispose() => _memberSubscription.cancel();

  void _invalidate() {
    _candidates = null;
    _memoSearch = null;
    _memoLimit = null;
    _memoSuggestions = null;
  }

  Future<List<Map<String, String?>>> suggestions(
    String search,
    int limit,
  ) async {
    if (!_loaded) await (_load ??= _loadParticipants());

    // Autocomplete rebuilds its options on every TextEditingController
    // notification. On Android the IME emits several of those per keystroke for
    // composing region updates alone, so an unchanged search is worth memoing.
    if (search == _memoSearch && limit == _memoLimit) {
      final memo = _memoSuggestions;
      if (memo != null) return memo;
    }

    final suggestions = <Map<String, String?>>[];
    for (final candidate in _candidateList) {
      if (candidate.matches(search)) {
        suggestions.add(candidate.toSuggestion());
      }
      if (suggestions.length > limit) {
        break;
      }
    }

    _memoSearch = search;
    _memoLimit = limit;
    _memoSuggestions = suggestions;
    return suggestions;
  }

  List<_MentionCandidate> get _candidateList => _candidates ??= [
    for (final user in room.getParticipants(_mentionMemberships))
      _candidateFor(user),
  ];

  _MentionCandidate _candidateFor(User user) {
    final cached = _byMxid[user.id];
    if (cached != null && cached.isFor(user)) return cached;
    return _byMxid[user.id] = _MentionCandidate(user);
  }

  /// With lazy loading the local member store only contains members who have
  /// recently spoken, so the full list has to come from the server once for
  /// lurkers to show up in the autocomplete. Afterwards the SDK keeps
  /// [Room.getParticipants] up to date from `/sync`, so this runs once per room
  /// and concurrent callers share the same request.
  Future<void> _loadParticipants() async {
    try {
      await room.requestParticipants(_mentionMemberships, true, true);
      _loaded = true;
    } catch (e, s) {
      Logs().w('Unable to load participants for mention suggestions', e, s);
      _load = null; // allow a later keystroke to retry
    }
    _invalidate();
  }
}

/// A participant with its search keys pre-computed. [slugify] is regex heavy,
/// so it must not run once per member on every keystroke.
class _MentionCandidate {
  final String mxid;
  final String mention;
  final String? displayName;
  final Uri? avatarUrl;

  final String _displayNameKey;
  final String _slugKey;
  final String _localpartKey;

  _MentionCandidate(User user)
    : mxid = user.id,
      mention = user.mention,
      displayName = user.displayName,
      avatarUrl = user.avatarUrl,
      _displayNameKey = user.displayName?.toLowerCase() ?? '',
      _slugKey = user.displayName == null
          ? ''
          : slugify(user.displayName!.toLowerCase()),
      _localpartKey = user.id.localpart.toLowerCase();

  bool isFor(User user) =>
      displayName == user.displayName && avatarUrl == user.avatarUrl;

  bool matches(String search) =>
      _displayNameKey.contains(search) ||
      _slugKey.contains(search) ||
      _localpartKey.contains(search);

  Map<String, String?> toSuggestion() => {
    'type': 'user',
    'mxid': mxid,
    'mention': mention,
    'displayname': displayName,
    'avatar_url': avatarUrl?.toString(),
  };
}
