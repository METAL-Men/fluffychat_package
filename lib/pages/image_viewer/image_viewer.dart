// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/config/themes.dart';
import 'package:fluffychat/l10n/l10n.dart'; // METAL
import 'package:fluffychat/metal/pages/room_selection_dialog.dart'; // METAL
import 'package:fluffychat/pages/image_viewer/image_viewer_view.dart';
import 'package:fluffychat/utils/platform_infos.dart';
// METAL: show_scaffold_dialog and share_scaffold_dialog imports removed.
// forwardAction no longer opens ShareScaffoldDialog.
import 'package:fluffychat/widgets/matrix.dart'; // METAL
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

import '../../utils/matrix_sdk_extensions/event_extension.dart';

class ImageViewer extends StatefulWidget {
  final Event event;
  final Timeline? timeline;
  final BuildContext outerContext;

  const ImageViewer(
    this.event, {
    required this.outerContext,
    this.timeline,
    super.key,
  });

  @override
  ImageViewerController createState() => ImageViewerController();
}

class ImageViewerController extends State<ImageViewer> {
  final FocusNode focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    allEvents =
        widget.timeline?.events
            .where(
              (event) => {
                MessageTypes.Image,
                MessageTypes.Sticker,
                if (PlatformInfos.supportsVideoPlayer) MessageTypes.Video,
              }.contains(event.messageType),
            )
            .toList()
            .reversed
            .toList() ??
        [widget.event];
    var index = allEvents.indexWhere(
      (event) => event.eventId == widget.event.eventId,
    );
    if (index < 0) index = 0;
    pageController = PageController(initialPage: index);
  }

  late final PageController pageController;

  late final List<Event> allEvents;

  void onKeyEvent(KeyEvent event) {
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowLeft:
        if (canGoBack) prevImage();
        break;
      case LogicalKeyboardKey.arrowRight:
        if (canGoNext) nextImage();
        break;
    }
  }

  Future<void> prevImage() async {
    await pageController.previousPage(
      duration: FluffyThemes.animationDuration,
      curve: FluffyThemes.animationCurve,
    );
    if (!mounted) return;
    setState(() {});
  }

  Future<void> nextImage() async {
    await pageController.nextPage(
      duration: FluffyThemes.animationDuration,
      curve: FluffyThemes.animationCurve,
    );
    if (!mounted) return;
    setState(() {});
  }

  int get _index => pageController.page?.toInt() ?? 0;

  Event get currentEvent => allEvents[_index];

  bool get canGoNext => _index < allEvents.length - 1;

  bool get canGoBack => _index > 0;

  /// Forward this image to another room.
  // METAL: closes the viewer, asks for a room in a small dialog over the chat
  // (RoomSelectionDialog) and sends the image there directly. Upstream opens
  // ShareScaffoldDialog and goes to the chosen room.
  Future<void> forwardAction() async {
    final matrixWidget = Matrix.of(context);
    final eventContent = currentEvent.content;
    final outerContext = widget.outerContext;

    // Ensure we have content to forward
    if (eventContent.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(L10n.of(context).oopsSomethingWentWrong)),
      );
      return;
    }

    // For image events, ensure we have the right structure expected by Matrix
    final contentToForward = Map<String, dynamic>.from(eventContent)
      ..remove('m.relates_to');

    // Ensure message type is correctly set
    if (!contentToForward.containsKey('msgtype')) {
      contentToForward['msgtype'] = 'm.image';
    }

    // Need to close the image viewer first
    Navigator.of(context).pop();

    if (!outerContext.mounted) return;
    // A custom dialog to handle room selection and direct forwarding
    final selectedRoomId = await showDialog<String>(
      context: outerContext,
      builder: (dialogContext) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: SizedBox(
          width: 450, // Set smaller fixed width
          height: 600, // Set smaller fixed height
          child: RoomSelectionDialog(
            clients: matrixWidget.widget.clients,
            store: matrixWidget.store,
            content: contentToForward,
          ),
        ),
      ),
    );

    // If a room ID was selected, send the event to it directly
    if (selectedRoomId == null || !outerContext.mounted) return;
    try {
      final room = matrixWidget.client.getRoomById(RoomId(selectedRoomId));
      if (room != null) {
        await room.sendEvent(contentToForward);
        if (!outerContext.mounted) return;
        ScaffoldMessenger.of(outerContext).showSnackBar(
          SnackBar(
            content: Text(
              // ignore: deprecated_member_use
              'Message forwarded to ${room.displayname}',
            ),
          ),
        );
      }
    } catch (e, s) {
      Logs().w('Error forwarding content', e, s);
      if (outerContext.mounted) {
        ScaffoldMessenger.of(
          outerContext,
        ).showSnackBar(SnackBar(content: Text('Error forwarding: $e')));
      }
    }
  }

  /// Save this file with a system call.
  void saveFileAction(BuildContext context) => currentEvent.saveFile(context);

  /// Save this file with a system call.
  void shareFileAction(BuildContext context) => currentEvent.shareFile(context);

  static const maxScaleFactor = 1.5;

  /// Go back if user swiped it away
  void onInteractionEnds(ScaleEndDetails endDetails) {
    if (PlatformInfos.usesTouchscreen == false) {
      if (endDetails.velocity.pixelsPerSecond.dy >
          MediaQuery.sizeOf(context).height * maxScaleFactor) {
        Navigator.of(context, rootNavigator: false).pop();
      }
    }
  }

  @override
  void dispose() {
    focusNode.dispose();
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ImageViewerView(this);
}
