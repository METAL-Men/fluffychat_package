// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/l10n/l10n.dart';
// METAL: hidden event types, and room names for ids in the preview.
import 'package:fluffychat/metal/utils/metal_utils.dart';
import 'package:fluffychat/metal/utils/room_name_resolver.dart';
import 'package:fluffychat/pages/chat_list/active_call_indicator.dart';
import 'package:fluffychat/pages/chat_list/unread_bubble.dart';
import 'package:fluffychat/utils/matrix_live_kit_calls/matrix_live_kit_call.dart';
import 'package:fluffychat/utils/matrix_sdk_extensions/matrix_locals.dart';
import 'package:fluffychat/utils/room_status_extension.dart';
import 'package:fluffychat/widgets/hover_builder.dart';
import 'package:fluffychat/widgets/typing_animation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

import '../../config/themes.dart';
import '../../utils/date_time_extension.dart';
import '../../widgets/avatar.dart';

class ChatListItem extends StatelessWidget {
  final Room room;
  final Room? space;
  final bool activeChat;
  final void Function(BuildContext context, [Offset? globalPosition])?
  onLongPress;
  final void Function()? onForget;
  final void Function() onTap;
  final String? filter;

  const ChatListItem(
    this.room, {
    this.activeChat = false,
    required this.onTap,
    this.onLongPress,
    this.onForget,
    this.filter,
    this.space,
    super.key,
  });

  // METAL: the preview shows room names instead of room ids and aliases.
  /// Process text to replace room IDs with resolved room names
  Future<String> _processRoomIdsInText(String text, Room room) async {
    if (text.isEmpty) return text;

    // Regular expression to find room IDs (!roomid:server.com) and room aliases (#alias:server.com)
    final roomIdRegex = RegExp(
      r'([!#][a-zA-Z0-9._%+-]+:[a-zA-Z0-9.-]+\.[a-zA-Z]{2,})',
    );

    var processedText = text;
    final matches = roomIdRegex.allMatches(text);

    for (final match in matches) {
      final roomId = match.group(1)!;
      try {
        final roomName = await RoomNameResolver.resolveRoomName(
          roomId,
          room.client,
        );
        processedText = processedText.replaceFirst(roomId, roomName);
      } catch (e) {
        // If resolution fails, keep the original room ID
        Logs().w('Failed to resolve room name for $roomId', e);
      }
    }

    return processedText;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final isMuted = room.pushRuleState != PushRuleState.notify;
    final typingText = room.getLocalizedTypingText(context);
    final lastEvent = room.lastEvent;
    final ownMessage = lastEvent?.senderId == room.client.userID;
    final directChatMatrixId = room.directChatMatrixID;
    final isDirectChat = directChatMatrixId != null;
    final hasNotifications = room.notificationCount > 0;
    // METAL: the time is bold whenever the row shows an unread dot, in
    // onSurface (error when highlighted) instead of primary.
    final isHighlighted = room.highlightCount > 0;
    final hasUnreadIndicator =
        hasNotifications || room.markedUnread || room.hasNewMessages;
    final backgroundColor = activeChat
        ? theme.colorScheme.secondaryContainer
        : null;
    final displayname = room.getLocalizedDisplayname(
      MatrixLocals(L10n.of(context)),
    );
    final filter = this.filter;
    if (filter != null && !displayname.toLowerCase().contains(filter)) {
      return const SizedBox.shrink();
    }

    // METAL: no preview line when the last event is of a hidden type.
    final hidePreview = MetalUtils.getListOfEventsToHide().contains(
      lastEvent?.type,
    );
    final needLastEventSender =
        lastEvent != null &&
        room.getState(EventTypes.RoomMember, lastEvent.senderId) == null;
    final space = this.space;
    final onLongPress = this.onLongPress;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Material(
        borderRadius: BorderRadius.circular(AppConfig.borderRadius),
        clipBehavior: Clip.hardEdge,
        color: backgroundColor,
        child: FutureBuilder(
          future: room.name.isEmpty ? room.loadHeroUsers() : null,
          builder: (context, _) => HoverBuilder(
            builder: (context, hovered) => GestureDetector(
              onLongPressStart: onLongPress == null
                  ? null
                  : (details) {
                      HapticFeedback.heavyImpact();
                      onLongPress.call(context, details.globalPosition);
                    },
              // Web context menu conflicts with native one
              onSecondaryTapDown: kIsWeb || onLongPress == null
                  ? null
                  : (details) =>
                        onLongPress.call(context, details.globalPosition),
              child: ListTile(
                minVerticalPadding: 16,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                leading: SizedBox(
                  width: Avatar.defaultSize,
                  height: Avatar.defaultSize,
                  child: Stack(
                    children: [
                      if (space != null)
                        Positioned(
                          top: 0,
                          left: 0,
                          child: Builder(
                            builder: (context) => Avatar(
                              shapeBorder: RoundedSuperellipseBorder(
                                side: BorderSide(
                                  width: 2,
                                  color:
                                      backgroundColor ??
                                      theme.colorScheme.surface,
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppConfig.spaceBorderRadius * 0.75,
                                ),
                              ),
                              borderRadius: BorderRadius.circular(
                                AppConfig.spaceBorderRadius * 0.75,
                              ),
                              mxContent: space.avatar,
                              size: Avatar.defaultSize * 0.75,
                              name: space.getLocalizedDisplayname(),
                            ),
                          ),
                        ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Avatar(
                          shapeBorder: space == null
                              ? room.isSpace
                                    ? RoundedSuperellipseBorder(
                                        side: BorderSide(
                                          width: 1,
                                          color: theme.dividerColor,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          AppConfig.spaceBorderRadius,
                                        ),
                                      )
                                    : null
                              : RoundedRectangleBorder(
                                  side: BorderSide(
                                    width: 2,
                                    color:
                                        backgroundColor ??
                                        theme.colorScheme.surface,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    Avatar.defaultSize,
                                  ),
                                ),
                          borderRadius: room.isSpace
                              ? BorderRadius.circular(
                                  AppConfig.spaceBorderRadius,
                                )
                              : null,
                          mxContent: room.avatar,
                          size: space != null
                              ? Avatar.defaultSize * 0.75
                              : Avatar.defaultSize,
                          name: displayname,
                          presenceUserId: directChatMatrixId,
                          presenceBackgroundColor: backgroundColor,
                        ),
                      ),
                    ],
                  ),
                ),
                title: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        displayname,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        softWrap: false,
                      ),
                    ),
                    if (isMuted)
                      const Padding(
                        padding: EdgeInsets.only(left: 4.0),
                        child: Icon(Icons.notifications_off_outlined, size: 16),
                      ),
                    if (room.isLowPriority)
                      Padding(
                        padding: EdgeInsets.only(
                          right: hasNotifications ? 4.0 : 0.0,
                        ),
                        child: Icon(
                          Icons.low_priority,
                          size: 16,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    if (room.isFavourite)
                      Padding(
                        padding: EdgeInsets.only(
                          right: hasNotifications ? 4.0 : 0.0,
                        ),
                        child: Icon(
                          Icons.push_pin,
                          size: 16,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    if (!room.isSpace && room.membership != Membership.invite)
                      Padding(
                        padding: const EdgeInsets.only(left: 4.0),
                        child: Text(
                          room.latestEventReceivedTime.localizedTimeShort(
                            context,
                          ),
                          style: TextStyle(
                            fontSize: 11,
                            // METAL: see hasUnreadIndicator above.
                            fontWeight: hasUnreadIndicator
                                ? FontWeight.bold
                                : null,
                            color: isHighlighted
                                ? theme.colorScheme.error
                                : hasUnreadIndicator
                                ? theme.colorScheme.onSurface
                                : null,
                          ),
                        ),
                      ),
                    // METAL: without a preview line the menu button sits here.
                    if (hidePreview && hovered && onLongPress != null)
                      _MenuButton(onLongPress),
                  ],
                ),
                // METAL: hidden event types have no preview line. The Row is
                // upstream's, one level deeper.
                subtitle: hidePreview
                    ? null
                    : Row(
                        children: [
                          if (room.hasActiveMatrixRtcCall)
                            Padding(
                              padding: const EdgeInsets.only(right: 4.0),
                              child: ActiveCallIndicator(room: room),
                            ),
                          if (typingText.isEmpty &&
                              ownMessage &&
                              room.lastEvent?.status.isSending == true) ...[
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator.adaptive(
                                strokeWidth: 2,
                              ),
                            ),
                            const SizedBox(width: 4),
                          ],
                          AnimatedSize(
                            clipBehavior: Clip.hardEdge,
                            duration: FluffyThemes.animationDuration,
                            curve: FluffyThemes.animationCurve,
                            child: typingText.isNotEmpty
                                ? Padding(
                                    padding: const EdgeInsets.only(right: 4.0),
                                    child: TypingAnimation(size: 4.0),
                                  )
                                : room.lastEvent?.relationshipType ==
                                      RelationshipTypes.thread
                                ? Container(
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: theme.colorScheme.outline,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        AppConfig.borderRadius,
                                      ),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0,
                                    ),
                                    margin: const EdgeInsets.only(right: 4.0),
                                    child: Row(
                                      mainAxisSize: .min,
                                      children: [
                                        Icon(
                                          Icons.message_outlined,
                                          size: 12,
                                          color: theme.colorScheme.outline,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          L10n.of(context).thread,
                                          style: TextStyle(fontSize: 11),
                                        ),
                                      ],
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                          Expanded(
                            child:
                                room.isSpace &&
                                    room.membership == Membership.join
                                ? Text(
                                    L10n.of(
                                      context,
                                    ).countChats(room.spaceChildren.length),
                                  )
                                : typingText.isNotEmpty
                                ? Text(
                                    typingText,
                                    style: TextStyle(
                                      color: theme.colorScheme.primary,
                                    ),
                                    maxLines: 1,
                                    softWrap: false,
                                  )
                                : FutureBuilder(
                                    key: ValueKey(
                                      '${lastEvent?.eventId}_${lastEvent?.type}_${lastEvent?.redacted}',
                                    ),
                                    future: needLastEventSender
                                        ? lastEvent.fetchSenderUser()
                                        : null,
                                    builder: (context, snapshot) {
                                      var body = lastEvent?.calcLocalizedBody(
                                        MatrixLocals(L10n.of(context)),
                                        hideReply: true,
                                        hideEdit: true,
                                        plaintextBody: true,
                                        removeMarkdown: true,
                                      );
                                      if (lastEvent != null &&
                                          body != null &&
                                          (!isDirectChat ||
                                              directChatMatrixId !=
                                                  room.lastEvent?.senderId)) {
                                        body = L10n.of(context).senderMessage(
                                          lastEvent.senderId ==
                                                  room.client.userID
                                              ? L10n.of(context).you
                                              : snapshot.data
                                                        ?.calcDisplayname() ??
                                                    lastEvent
                                                        .senderFromMemoryOrFallback
                                                        .calcDisplayname(),
                                          body,
                                        );
                                      }
                                      final inviteText =
                                          room.membership == Membership.invite
                                          ? room
                                                    .getState(
                                                      EventTypes.RoomMember,
                                                      room.client.userID!,
                                                    )
                                                    ?.content
                                                    .tryGet<String>('reason') ??
                                                (isDirectChat
                                                    ? L10n.of(
                                                        context,
                                                      ).newChatRequest
                                                    : L10n.of(
                                                        context,
                                                      ).inviteGroupChat)
                                          : null;
                                      // METAL: room ids in the preview become
                                      // room names; a redacted last message
                                      // shows nothing.
                                      return FutureBuilder<String>(
                                        future: _processRoomIdsInText(
                                          inviteText ??
                                              body ??
                                              L10n.of(context).noMessagesYet,
                                          room,
                                        ),
                                        builder: (context, processedSnapshot) {
                                          if (room.lastEvent?.redacted ==
                                              true) {
                                            return const SizedBox.shrink();
                                          }

                                          return Text(
                                            processedSnapshot.data ??
                                                inviteText ??
                                                body ??
                                                L10n.of(context).emptyChat,
                                            softWrap: false,
                                            maxLines:
                                                room.notificationCount >= 1
                                                ? 2
                                                : 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              decoration:
                                                  room.lastEvent?.redacted ==
                                                      true
                                                  ? TextDecoration.lineThrough
                                                  : null,
                                            ),
                                          );
                                        },
                                      );
                                    },
                                  ),
                          ),
                          const SizedBox(width: 8),
                          UnreadBubble(room: room),
                          if (hovered && onLongPress != null)
                            _MenuButton(onLongPress),
                        ],
                      ),
                onTap: onTap,
                trailing: onForget == null
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.delete_outlined),
                        onPressed: onForget,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Upstream's hover menu button, used in two places by METAL's row.
class _MenuButton extends StatelessWidget {
  final void Function(BuildContext context, [Offset? globalPosition])
  onLongPress;

  const _MenuButton(this.onLongPress);

  @override
  Widget build(BuildContext context) => IconButton(
    iconSize: 20,
    padding: EdgeInsets.zero,
    hoverColor: Colors.transparent,
    splashColor: Colors.transparent,
    mouseCursor: MouseCursor.defer,
    constraints: const BoxConstraints(),
    style: IconButton.styleFrom(
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    icon: Icon(Icons.adaptive.more_outlined),
    onPressed: () => onLongPress(context),
  );
}
