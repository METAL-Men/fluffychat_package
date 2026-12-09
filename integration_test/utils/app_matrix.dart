// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/widgets/fluffy_chat_app.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:flutter_test/flutter_test.dart';

// test/metal/app_matrix_test.dart imports this file under `flutter test`:
// keep it free of `package:integration_test` imports.

/// Finds the `Matrix` whose state the app's pages use: the one
/// `FluffyChatApp` builds. METAL Connect also puts a `Matrix` above the app
/// (`metalAppShell`), so `find.byType(Matrix)` alone finds two.
Finder findAppMatrix() => find.descendant(
  of: find.byType(FluffyChatApp),
  matching: find.byType(Matrix),
);
