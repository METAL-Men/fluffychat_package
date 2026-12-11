// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// The integration tests read the app's Matrix client through
// `findAppMatrix`. METAL Connect starts with two `Matrix` widgets: the outer
// one from `metalAppShell` and the one `FluffyChatApp` builds. The lookup has
// to pick the one the app's pages see.

import 'package:fluffychat/metal/metal_app_shell.dart';
import 'package:fluffychat/widgets/fluffy_chat_app.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../integration_test/utils/app_matrix.dart';
import '../helpers/fake_client.dart';
import '../helpers/pump_matrix.dart';

void main() {
  testWidgetsThenUnmount(
    'findAppMatrix finds the Matrix the app pages use, under metalAppShell',
    (tester) async {
      final client = await pumpLoggedInClient(tester);
      final store = await initFakeAppSettings();
      const pageKey = ValueKey('app_page');

      await tester.pumpWidget(
        metalAppShell(
          clients: [client],
          store: store,
          router: FluffyChatApp.router,
          app: FluffyChatApp(
            clients: [client],
            store: store,
            appLockSettings: (pincode: null, useBiometrics: false),
            testWidget: const SizedBox(key: pageKey),
          ),
        ),
      );
      await pumpL10n(tester);

      // The tree METAL Connect starts with has two.
      expect(find.byType(Matrix), findsNWidgets(2));

      final pageMatrix = Matrix.of(tester.element(find.byKey(pageKey)));
      expect(tester.state<MatrixState>(findAppMatrix()), same(pageMatrix));
    },
  );

  testWidgetsThenUnmount(
    'disposeAppClients stops the client both Matrix widgets hold, once',
    (tester) async {
      final client = await pumpLoggedInClient(tester);
      final store = await initFakeAppSettings();

      await tester.pumpWidget(
        metalAppShell(
          clients: [client],
          store: store,
          router: FluffyChatApp.router,
          app: FluffyChatApp(
            clients: [client],
            store: store,
            appLockSettings: (pincode: null, useBiometrics: false),
            testWidget: const SizedBox(),
          ),
        ),
      );
      await pumpL10n(tester);
      expect(find.byType(Matrix), findsNWidgets(2));

      final disposed = await tester.runAsync(disposeAppClients);
      expect(disposed, {client});
    },
  );

  testWidgets('disposeAppClients does nothing without a Matrix', (
    tester,
  ) async {
    await tester.pumpWidget(const SizedBox());
    expect(await tester.runAsync(disposeAppClients), isEmpty);
  });
}
