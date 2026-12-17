// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Characterization tests for the "New chat" page
// (lib/pages/new_private_chat/). Row ids refer to
// docs/testing/metal-test-map.md.

// url_launcher_platform_interface comes in through url_launcher.
// ignore_for_file: depend_on_referenced_packages

import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/pages/new_private_chat/new_private_chat.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../helpers/fake_client.dart';
import '../helpers/fake_url_launcher.dart';
import '../helpers/pump_matrix.dart';

Future<GoRouter> _pumpNewChat(WidgetTester tester, Client client) async {
  usePhoneScreen(tester);
  final router = await pumpMatrixRouter(
    tester,
    [client],
    home: const NewPrivateChat(deeplink: null),
    routes: [landingRoute('/rooms/newgroup')],
  );
  await tester.pumpAndSettle();
  return router;
}

L10n _l10n(WidgetTester tester) =>
    L10n.of(tester.element(find.byType(NewPrivateChat)));

void main() {
  group('CHAT-28 the new chat page', () {
    testWidgets('"Help" opens the METAL Connect help page', (tester) async {
      final launcher = useFakeUrlLauncher();
      final client = await pumpLoggedInClient(tester);
      await _pumpNewChat(tester, client);

      await tester.tap(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.widgetWithText(TextButton, _l10n(tester).help),
        ),
      );
      await tester.pump();

      expect(launcher.launched, [
        (
          'https://metal.men/connect-app-help',
          PreferredLaunchMode.externalApplication,
        ),
      ]);
    });

    testWidgets('has no share-invite-link, QR scan or QR code', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await _pumpNewChat(tester, client);
      final l10n = _l10n(tester);

      expect(find.text(l10n.shareInviteLink), findsNothing);
      expect(find.byIcon(Icons.adaptive.share_outlined), findsNothing);
      expect(find.byIcon(Icons.share_outlined), findsNothing);
      expect(find.byIcon(Icons.ios_share_outlined), findsNothing);
      expect(find.text(l10n.scanQrCode), findsNothing);
      expect(find.byIcon(Icons.qr_code_scanner_outlined), findsNothing);
      expect(find.byType(PrettyQrView), findsNothing);

      // What is left: the member's own id and "Create group".
      expect(
        tester
            .widgetList<ListTile>(find.byType(ListTile))
            .map((tile) => (tile.title! as Text).data),
        [l10n.createGroup],
      );
      expect(
        find.textContaining(fakeUserId, findRichText: true),
        findsOneWidget,
      );
      expect(find.text(l10n.searchForUsers), findsOneWidget);
    });

    testWidgets('"Create group" goes to /rooms/newgroup', (tester) async {
      final client = await pumpLoggedInClient(tester);
      final router = await _pumpNewChat(tester, client);

      await tester.tap(find.text(_l10n(tester).createGroup));
      await tester.pumpAndSettle();

      expect(routerLocation(router).toString(), '/rooms/newgroup');
    });
  });
}
