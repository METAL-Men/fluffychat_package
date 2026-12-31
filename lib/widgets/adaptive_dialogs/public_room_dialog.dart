// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:collection/collection.dart'; // METAL
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/metal/utils/room_name_resolver.dart'; // METAL
import 'package:fluffychat/metal/utils/show_matrix_dialog.dart'; // METAL
import 'package:fluffychat/utils/fluffy_share.dart';
import 'package:fluffychat/widgets/adaptive_dialogs/show_ok_cancel_alert_dialog.dart';
import 'package:fluffychat/widgets/adaptive_dialogs/show_text_input_dialog.dart';
import 'package:flutter/services.dart';
import 'package:flutter_linkify/flutter_linkify.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

import '../../config/themes.dart';
import '../../utils/url_launcher.dart';
import '../avatar.dart';
import '../future_loading_dialog.dart';
import '../hover_builder.dart';
import '../matrix.dart';
import '../mxc_image_viewer.dart';
import 'adaptive_dialog_action.dart';

class PublicRoomDialog extends StatelessWidget {
  final String? roomAlias;
  final PublishedRoomsChunk? chunk;
  final List<String>? via;

  const PublicRoomDialog({super.key, this.roomAlias, this.chunk, this.via});

  Future<void> _joinRoom(BuildContext context) async {
    final l10n = L10n.of(context);
    final client = Matrix.of(context).client;
    final chunk = this.chunk;
    final knock = chunk?.joinRule == 'knock';
    final result = await showFutureLoadingDialog<String>(
      context: context,
      future: () async {
        if (chunk != null &&
            client.getRoomById(RoomId(chunk.roomId)) != null &&
            client.getRoomById(RoomId(chunk.roomId))?.membership !=
                Membership.leave) {
          return chunk.roomId;
        }
        final roomId = chunk != null && knock
            ? await client.knockRoom(chunk.roomId, via: via)
            : await client.joinRoom(roomAlias ?? chunk!.roomId, via: via);

        if (!knock && client.getRoomById(RoomId(roomId)) == null) {
          await client.waitForRoomInSync(RoomId(roomId));
        }
        return roomId;
      },
    );
    final roomId = result.result;
    if (roomId == null) return;
    if (!context.mounted) return;
    if (knock && client.getRoomById(RoomId(roomId)) == null) {
      Navigator.of(context).pop<bool>(true);
      await showOkAlertDialog(
        context: context,
        title: l10n.youHaveKnocked,
        message: l10n.pleaseWaitUntilInvited,
      );
      return;
    }
    if (result.error != null) return;
    if (!context.mounted) return;
    Navigator.of(context).pop<bool>(true);
    // don't open the room if the joined room is a space
    if (chunk?.roomType != 'm.space' &&
        !client.getRoomById(RoomId(result.result!))!.isSpace) {
      context.go('/rooms/$roomId');
    } else {
      // METAL: push, so that back returns from the space.
      context.push('/rooms?spaceId=$roomId');
    }
    return;
  }

  bool _testRoom(PublishedRoomsChunk r) => r.canonicalAlias == roomAlias;

  Future<PublishedRoomsChunk> _search(BuildContext context) async {
    final l10n = L10n.of(context);
    final chunk = this.chunk;
    if (chunk != null) return chunk;
    // METAL: a room id is looked up in the server's public-room list by id.
    // Upstream only searches by alias. From here to the end of the method.
    final roomAlias = this.roomAlias;
    final client = Matrix.of(context).client;
    if (roomAlias != null && roomAlias.startsWith('!')) {
      try {
        final serverDomain = roomAlias.split(':').last;
        final query = await client.queryPublicRooms(
          server: serverDomain,
          limit: 50,
        );

        // Find the room by room ID
        final foundRoom = query.chunk.firstWhereOrNull(
          (chunk) => chunk.roomId == roomAlias,
        );

        if (foundRoom != null) {
          return foundRoom;
        } else {
          Logs().w('Room not found in public rooms results');
        }
      } catch (e) {
        Logs().w('Failed to search for room ID: $e');
      }
    }

    // For room aliases, use the original logic
    if (roomAlias != null && roomAlias.startsWith('#')) {
      try {
        final query = await client.queryPublicRooms(
          server: roomAlias.domain,
          filter: PublicRoomQueryFilter(genericSearchTerm: roomAlias),
        );
        if (!query.chunk.any(_testRoom)) {
          throw (l10n.noRoomsFound);
        }
        return query.chunk.firstWhere(_testRoom);
      } catch (e) {
        Logs().w('Failed to search for room alias: $e');
        throw (l10n.noRoomsFound);
      }
    }
    throw (l10n.noRoomsFound);
  }

  // METAL: the name shown at the top of the dialog: from the public-room
  // list if it has one, otherwise from RoomNameResolver.
  Future<String> _getRoomDisplayName(BuildContext context) async {
    final client = Matrix.of(context).client;
    // If we already have a chunk with a name, use it
    final chunkName = chunk?.name;
    if (chunkName != null) return chunkName;

    // If we have a room alias, try to get the room name from it
    if (roomAlias != null) {
      try {
        final foundChunk = await _search(context);
        final foundName = foundChunk.name;
        if (foundName != null) return foundName;
      } catch (e) {
        Logs().w('Search failed for room alias: $e');
        // Search failed, continue to fallback
      }
    }

    // For room IDs (either from chunk or roomAlias), use the centralized resolver
    final roomId = chunk?.roomId ?? roomAlias;
    if (roomId != null && (roomId.startsWith('!') || roomId.startsWith('#'))) {
      return RoomNameResolver.resolveRoomName(roomId, client);
    }

    // Fallback to original logic
    return chunk?.name ?? roomAlias?.localpart ?? chunk?.roomId ?? 'Unknown';
  }

  @override
  Widget build(BuildContext context) {
    final roomAlias = this.roomAlias ?? chunk?.canonicalAlias;
    final roomLink = roomAlias ?? chunk?.roomId;
    final roomId = chunk?.roomId;
    var copied = false;
    return AlertDialog.adaptive(
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 256),
        child: FutureBuilder<PublishedRoomsChunk>(
          future: _search(context),
          builder: (context, snapshot) {
            final theme = Theme.of(context);

            final profile = snapshot.data;
            final avatar = profile?.avatarUrl;
            final topic = profile?.topic;
            return SingleChildScrollView(
              child: Column(
                spacing: 8,
                mainAxisSize: .min,
                crossAxisAlignment: .stretch,
                children: [
                  Row(
                    spacing: 12,
                    children: [
                      Avatar(
                        mxContent: avatar,
                        // METAL: never null.
                        name: profile?.name ?? roomLink ?? 'Unknown',
                        size: Avatar.defaultSize * 1.5,
                        onTap: avatar != null
                            // METAL: showMatrixDialog keeps Matrix above
                            // the viewer.
                            ? () => showMatrixDialog(
                                context: context,
                                builder: (_) => MxcImageViewer(avatar),
                              )
                            : null,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: .start,
                          children: [
                            // METAL: the room's name once it is resolved
                            // (_getRoomDisplayName); upstream's text until
                            // then.
                            FutureBuilder<String>(
                              future: _getRoomDisplayName(context),
                              builder: (context, nameSnapshot) => Text(
                                nameSnapshot.data ??
                                    profile?.name ??
                                    roomLink ??
                                    profile?.roomId ??
                                    ' - ',
                                maxLines: 1,
                                overflow: .ellipsis,
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                            const SizedBox(height: 8),
                            if (roomLink != null)
                              HoverBuilder(
                                builder: (context, hovered) => StatefulBuilder(
                                  builder: (context, setState) => MouseRegion(
                                    cursor: SystemMouseCursors.click,
                                    child: GestureDetector(
                                      onTap: () {
                                        Clipboard.setData(
                                          ClipboardData(text: roomLink),
                                        );
                                        setState(() {
                                          copied = true;
                                        });
                                      },
                                      child: RichText(
                                        text: TextSpan(
                                          children: [
                                            WidgetSpan(
                                              child: Padding(
                                                padding: const EdgeInsets.only(
                                                  right: 4.0,
                                                ),
                                                child: AnimatedScale(
                                                  duration: FluffyThemes
                                                      .animationDuration,
                                                  curve: FluffyThemes
                                                      .animationCurve,
                                                  scale: hovered
                                                      ? 1.33
                                                      : copied
                                                      ? 1.25
                                                      : 1.0,
                                                  child: Icon(
                                                    copied
                                                        ? Icons.check_circle
                                                        : Icons.copy,
                                                    size: 12,
                                                    color: copied
                                                        ? Colors.green
                                                        : null,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            TextSpan(text: roomLink),
                                          ],
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(fontSize: 10),
                                        ),
                                        maxLines: 1,
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                            if (profile?.numJoinedMembers != null)
                              Text(
                                L10n.of(context).countParticipants(
                                  profile?.numJoinedMembers ?? 0,
                                ),
                                style: const TextStyle(fontSize: 10),
                                textAlign: TextAlign.center,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (topic != null && topic.isNotEmpty)
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: 200),
                      child: Scrollbar(
                        thumbVisibility: true,
                        trackVisibility: true,
                        child: SingleChildScrollView(
                          child: SelectableLinkify(
                            text: topic,
                            textScaleFactor: MediaQuery.textScalerOf(
                              context,
                            ).scale(1),
                            textAlign: .start,
                            options: const LinkifyOptions(humanize: false),
                            style: TextStyle(
                              color: theme.colorScheme.onSurface,
                            ),
                            linkStyle: TextStyle(
                              color: theme.colorScheme.primary,
                              decoration: TextDecoration.underline,
                              decorationColor: theme.colorScheme.primary,
                            ),
                            onOpen: (url) =>
                                UrlLauncher(context, url.url).launchUrl(),
                          ),
                        ),
                      ),
                    ),

                  Row(
                    mainAxisAlignment: .spaceBetween,
                    spacing: 4,
                    children: [
                      if (roomId != null)
                        AdaptiveIconTextButton(
                          label: L10n.of(context).report,
                          icon: Icons.gavel_outlined,
                          onTap: () async {
                            Navigator.of(context).pop();
                            final reason = await showTextInputDialog(
                              context: context,
                              title: L10n.of(context).whyDoYouWantToReportThis,
                              okLabel: L10n.of(context).report,
                              cancelLabel: L10n.of(context).cancel,
                              hintText: L10n.of(context).reason,
                            );
                            if (reason == null || reason.isEmpty) return;
                            if (!context.mounted) return;
                            await showFutureLoadingDialog(
                              context: context,
                              future: () => Matrix.of(
                                context,
                              ).client.reportRoom(RoomId(roomId), reason),
                            );
                          },
                        ),
                      AdaptiveIconTextButton(
                        label: L10n.of(context).copy,
                        icon: Icons.copy_outlined,
                        onTap: () =>
                            Clipboard.setData(ClipboardData(text: roomLink!)),
                      ),
                      AdaptiveIconTextButton(
                        label: L10n.of(context).share,
                        icon: Icons.adaptive.share,
                        onTap: () => FluffyShare.share(
                          'https://matrix.to/#/$roomLink',
                          context,
                        ),
                      ),
                    ],
                  ),
                  AdaptiveDialogInkWell(
                    onTap: () => _joinRoom(context),
                    child: Text(
                      // METAL: "Knock" unless the member has joined.
                      // Upstream: unless the client knows the room at all.
                      chunk?.joinRule == 'knock' &&
                              (Matrix.of(context).client
                                      .getRoomById(RoomId(chunk!.roomId))
                                      ?.membership !=
                                  Membership.join)
                          ? L10n.of(context).knock
                          : chunk?.roomType == 'm.space'
                          ? L10n.of(context).joinSpace
                          : L10n.of(context).joinRoom,
                      style: TextStyle(color: theme.colorScheme.secondary),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
