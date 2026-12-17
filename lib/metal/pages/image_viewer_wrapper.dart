// SPDX-FileCopyrightText: 2025-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/pages/image_viewer/image_viewer.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

/// Wrapper to ensure ImageViewer has access to Matrix context
class ImageViewerWrapper extends StatelessWidget {
  final Event event;
  final Timeline? timeline;
  final BuildContext outerContext;

  const ImageViewerWrapper(
    this.event, {
    required this.outerContext,
    this.timeline,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Get Matrix context from the parent to pass down
    final matrixWidget = Matrix.of(context);

    // Pass the Matrix widget down to the ImageViewer
    return Matrix(
      clients: matrixWidget.widget.clients,
      store: matrixWidget.store,
      listensToClients: false,
      child: Builder(
        builder: (matrixContext) =>
            ImageViewer(event, outerContext: outerContext, timeline: timeline),
      ),
    );
  }
}
