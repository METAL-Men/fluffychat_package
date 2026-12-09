// SPDX-FileCopyrightText: 2025-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/widgets/matrix.dart';
import 'package:material_ui/material_ui.dart';

/// Shows a dialog with the Matrix context preserved.
/// This ensures that Matrix.of(context) is available inside the dialog.
Future<T?> showMatrixDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) async {
  final matrixWidget = Matrix.of(context);

  return showDialog<T>(
    context: context,
    builder: (dialogContext) => Matrix(
      clients: matrixWidget.widget.clients,
      store: matrixWidget.store,
      listensToClients: false,
      child: Builder(builder: (matrixContext) => builder(matrixContext)),
    ),
  );
}
