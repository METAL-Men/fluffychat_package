// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/config/themes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

class UnreadBubble extends StatelessWidget {
  final Room room;
  const UnreadBubble({required this.room, super.key});

  // METAL: every chat list dot uses one diameter, whether or not it carries a
  // notification count. Upstream shrinks the countless dot to 14.
  static const double bubbleSize = 20.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unread = room.isUnreadOrInvited;
    final hasNotifications = room.notificationCount > 0;
    // METAL: one size (see bubbleSize). A count wider than one digit stretches
    // the bubble into a pill, but the height stays at bubbleSize so the dots
    // stay visually aligned.
    final showBubble = hasNotifications || unread || room.hasNewMessages;
    final digits = hasNotifications
        ? room.notificationCount.toString().length
        : 1;
    return AnimatedContainer(
      duration: FluffyThemes.animationDuration,
      curve: FluffyThemes.animationCurve,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 7),
      // METAL: fixed height, width from the digit count
      height: showBubble ? bubbleSize : 0,
      width: showBubble ? (bubbleSize - 9) * digits + 9 : 0,
      decoration: BoxDecoration(
        color: room.highlightCount > 0
            ? theme.colorScheme.error
            // METAL: neutral onSurface dot instead of primary/primaryContainer
            : theme.colorScheme.onSurface,
        borderRadius: BorderRadius.circular(bubbleSize),
      ),
      // METAL: a room that is only marked unread shows a dot with no number
      child: hasNotifications
          ? Text(
              room.notificationCount.toString(),
              style: TextStyle(
                color: room.highlightCount > 0
                    ? theme.colorScheme.onError
                    // METAL: surface on the onSurface dot
                    : theme.colorScheme.surface,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              textAlign: .center,
            )
          : const SizedBox.shrink(),
    );
  }
}
