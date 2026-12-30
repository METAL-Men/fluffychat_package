// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// METAL Connect starts with two `Matrix` widgets (see app_matrix_test.dart).
// The outer one, from `metalAppShell`, exists so dialogs opened on
// FluffyChatApp's outer Navigator find `Matrix.of(context)`. METAL's dialog
// wrappers build a `Matrix` for the dialog's lifetime for the same reason.
// None of these may also register everything the app's own `Matrix`
// registers, or every client event is handled twice. Nor may one shut the
// shared clients down when it goes away: FluffyChat 2.12.1 disposes them in
// `MatrixState.dispose`, which would cut the member off after any dialog.

import 'package:fluffychat/metal/metal_app_shell.dart';
import 'package:fluffychat/metal/utils/show_matrix_dialog.dart';
import 'package:fluffychat/widgets/fluffy_chat_app.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
// The package comes in through the fluffychat dependency.
// ignore: depend_on_referenced_packages
import 'package:matrix/matrix.dart';

import '../../integration_test/utils/app_matrix.dart';
import '../helpers/fake_client.dart';
import '../helpers/pump_matrix.dart';

const _pageKey = ValueKey('outer_matrix_page');

/// Pumps the tree METAL Connect starts with, as main.dart does: one clients
/// list shared by `metalAppShell` and `FluffyChatApp`.
Future<Client> _pumpApp(WidgetTester tester) async {
  final client = await pumpLoggedInClient(tester);
  final store = await initFakeAppSettings();
  final clients = [client];
  await tester.pumpWidget(
    metalAppShell(
      clients: clients,
      store: store,
      router: FluffyChatApp.router,
      app: FluffyChatApp(
        clients: clients,
        store: store,
        appLockSettings: (pincode: null, useBiometrics: false),
        testWidget: const SizedBox(key: _pageKey),
      ),
    ),
  );
  await pumpL10n(tester);
  return client;
}

/// Whether [client] still syncs. A disposed client skips the request without
/// an error, and there is no way to bring it back.
Future<bool> _stillSyncs(WidgetTester tester, Client client) async {
  var syncs = 0;
  final sub = client.onSync.stream.listen((_) => syncs++);
  await tester.runAsync(client.oneShotSync);
  await tester.runAsync(sub.cancel);
  return syncs > 0;
}

void main() {
  testWidgetsThenUnmount(
    "metalAppShell's outer Matrix registers no client subscriptions",
    (tester) async {
      final client = await _pumpApp(tester);

      expect(find.byType(Matrix), findsNWidgets(2));
      final inner = tester.state<MatrixState>(findAppMatrix());
      final outer = tester.state<MatrixState>(
        find.ancestor(
          of: find.byType(FluffyChatApp),
          matching: find.byType(Matrix),
        ),
      );
      expect(outer, isNot(same(inner)));

      // The app's own Matrix handles the client.
      expect(inner.onRoomKeyRequestSub, contains(client.clientName));
      expect(inner.onKeyVerificationRequestSub, contains(client.clientName));
      expect(inner.onLogoutSub, contains(client.clientName));
      expect(inner.onUiaRequest, contains(client.clientName));

      // The outer one only provides MatrixState to dialogs. The first four
      // maps are what fail before the fix; onNotification and backgroundPush
      // are empty on a desktop host regardless (no web, no mobile).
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
      expect(outer.store, same(inner.store));
    },
  );

  testWidgetsThenUnmount(
    "showMatrixDialog's Matrix registers no client subscriptions",
    (tester) async {
      final client = await _pumpApp(tester);
      const dialogKey = ValueKey('outer_matrix_dialog');

      // ignore: unawaited_futures
      showMatrixDialog<void>(
        context: tester.element(find.byKey(_pageKey)),
        builder: (_) => const SizedBox(key: dialogKey),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(dialogKey), findsOneWidget);

      final dialogMatrix = tester.state<MatrixState>(
        find
            .ancestor(of: find.byKey(dialogKey), matching: find.byType(Matrix))
            .first,
      );
      final inner = tester.state<MatrixState>(findAppMatrix().first);
      expect(dialogMatrix, isNot(same(inner)));

      expect(inner.onLogoutSub, contains(client.clientName));
      expect(dialogMatrix.onRoomKeyRequestSub, isEmpty);
      expect(dialogMatrix.onKeyVerificationRequestSub, isEmpty);
      expect(dialogMatrix.onLogoutSub, isEmpty);
      expect(dialogMatrix.onUiaRequest, isEmpty);
      expect(dialogMatrix.client, same(client));
    },
  );

  testWidgetsThenUnmount(
    'closing a showMatrixDialog leaves the client running',
    (tester) async {
      final client = await _pumpApp(tester);
      const dialogKey = ValueKey('outer_matrix_dialog');
      expect(await _stillSyncs(tester, client), isTrue);

      // ignore: unawaited_futures
      showMatrixDialog<void>(
        context: tester.element(find.byKey(_pageKey)),
        builder: (_) => const SizedBox(key: dialogKey),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      Navigator.of(tester.element(find.byKey(dialogKey))).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(dialogKey), findsNothing);

      expect(await _stillSyncs(tester, client), isTrue);
    },
  );

  testWidgetsThenUnmount("the app's own Matrix still stops the client", (
    tester,
  ) async {
    final client = await _pumpApp(tester);
    await unmountAndRunOutTimers(tester);
    expect(await _stillSyncs(tester, client), isFalse);
  });
}
