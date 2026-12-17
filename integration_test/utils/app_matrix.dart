// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/widgets/fluffy_chat_app.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:flutter/widgets.dart' show StatefulElement;
import 'package:flutter_test/flutter_test.dart';
import 'package:matrix/matrix.dart';

// test/metal/app_matrix_test.dart imports this file under `flutter test`:
// keep it free of `package:integration_test` imports.

/// Finds the `Matrix` whose state the app's pages use: the one
/// `FluffyChatApp` builds. METAL Connect also puts a `Matrix` above the app
/// (`metalAppShell`), so `find.byType(Matrix)` alone finds two.
Finder findAppMatrix() => find.descendant(
  of: find.byType(FluffyChatApp),
  matching: find.byType(Matrix),
);

/// Stops the Matrix clients held by every mounted `Matrix` widget and
/// returns them.
///
/// Each integration test calls `app.main()` again, which loads the stored
/// session into new `Client` objects. The test framework only unmounts the
/// widget tree, so without this the clients of earlier tests keep syncing
/// the same session. Since FluffyChat 2.11.6 asks Synapse for refresh tokens
/// (`enableSoftLogout` defaults to true), access tokens expire after 5
/// minutes, and those copies then race to refresh one token: the losers
/// clear the database they all share, and the winner is left retrying
/// without a refresh token for the rest of the run.
///
/// The database stays open, as in `notificationTapBackground`: the next
/// `app.main()` opens it again, and work still pending in a stopped client
/// must not hit a closed database.
Future<Set<Client>> disposeAppClients() async {
  final clients = find
      .byType(Matrix, skipOffstage: false)
      .evaluate()
      .whereType<StatefulElement>()
      .map((element) => element.state)
      .whereType<MatrixState>()
      .expand((state) => state.widget.clients)
      .toSet();
  for (final client in clients) {
    await client.dispose(closeDatabase: false);
  }
  return clients;
}
