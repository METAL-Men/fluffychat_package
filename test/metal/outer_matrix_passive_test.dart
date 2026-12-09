// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// METAL Connect starts with two `Matrix` widgets (see app_matrix_test.dart).
// The outer one, from `metalAppShell`, exists so dialogs opened on
// FluffyChatApp's outer Navigator find `Matrix.of(context)`. It must not also
// register everything the app's own `Matrix` registers, or every client event
// is handled twice.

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
    "metalAppShell's outer Matrix registers no client subscriptions",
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

      final matrixFinder = find.byType(Matrix);
      expect(matrixFinder, findsNWidgets(2));
      final inner = tester.state<MatrixState>(findAppMatrix());
      final outer = tester.state<MatrixState>(
        matrixFinder.first == findAppMatrix().first
            ? matrixFinder.last
            : matrixFinder.first,
      );
      expect(outer, isNot(same(inner)));

      // The app's own Matrix handles the client.
      expect(inner.onRoomKeyRequestSub, contains(client.clientName));
      expect(inner.onKeyVerificationRequestSub, contains(client.clientName));
      expect(inner.onLogoutSub, contains(client.clientName));
      expect(inner.onUiaRequest, contains(client.clientName));

      // The outer one only provides MatrixState to dialogs.
      expect(outer.onRoomKeyRequestSub, isEmpty);
      expect(outer.onKeyVerificationRequestSub, isEmpty);
      expect(outer.onLogoutSub, isEmpty);
      expect(outer.onUiaRequest, isEmpty);
      expect(outer.onNotification, isEmpty);
      expect(outer.onReceipts, isEmpty);
      expect(outer.backgroundPush, isNull);

      // What dialogs read from it still works.
      expect(outer.client, same(client));
      expect(outer.widget.clients, [client]);
      expect(outer.store, same(store));
    },
  );
}
