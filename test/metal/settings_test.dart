// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Characterization tests for the settings list (lib/pages/settings/) and
// Settings > Security (lib/pages/settings_security/). Row ids refer to
// docs/testing/metal-test-map.md. Profile (SET-2) and Style (SET-4) are app
// pages and are tested in the app.
//
// Each page is the real one, mounted below `Matrix` on a phone-sized screen.
// The METAL backend is answered by a MockClient and the URL launcher is a
// fake, so nothing leaves the machine.

// url_launcher_platform_interface comes in through url_launcher.
// ignore_for_file: depend_on_referenced_packages

import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/metal/widgets/app_version.dart';
import 'package:fluffychat/metal/widgets/powered_by_apexive_widget.dart';
import 'package:fluffychat/metal/widgets/tap_to_profile_manager_widget.dart';
import 'package:fluffychat/pages/chat_list/navigation_rail.dart';
import 'package:fluffychat/pages/settings/settings.dart';
import 'package:fluffychat/pages/settings_security/settings_security.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../helpers/fake_client.dart';
import '../helpers/fake_url_launcher.dart';
import '../helpers/pump_matrix.dart';

const _capabilitiesRoute = '/client/v3/capabilities';

/// The METAL backend's address for [path], as the app must request it.
const _metalApi = 'https://us-central1-metal-men-8caa8.cloudfunctions.net/api';

/// A phone as wide as [usePhoneScreen]'s but tall enough to show a whole
/// settings page without scrolling.
void _useTallPhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(400, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Mounts [page] at `/` below `Matrix`, with a landing page at each of
/// [landings], and waits for its first requests.
Future<GoRouter> _pumpPage(
  WidgetTester tester,
  Client client,
  Widget page, {
  List<String> landings = const [],
}) async {
  _useTallPhoneScreen(tester);
  final router = await pumpMatrixRouter(
    tester,
    [client],
    home: page,
    routes: [for (final path in landings) landingRoute(path)],
  );
  await pumpWithRequests(tester);
  return router;
}

L10n _l10n(WidgetTester tester) =>
    L10n.of(tester.element(find.byType(Scaffold).first));

/// The backend's answers, by request path. A path that is not listed gets
/// a 404. Every request is added to [requests].
MockClient _metalBackend(
  Map<String, http.Response> answers,
  List<http.Request> requests,
) => MockClient((request) async {
  requests.add(request);
  return answers[request.url.path] ?? http.Response('not found', 404);
});

void main() {
  group('SET-1 the settings page', () {
    late FakeUrlLauncher launcher;

    setUp(() {
      launcher = useFakeUrlLauncher();
      PackageInfo.setMockInitialValues(
        appName: 'METAL Connect',
        packageName: 'men.metal',
        version: '2.6.00019-metal',
        buildNumber: '3625',
        buildSignature: '',
      );
    });

    testWidgets('has Logout in the app bar and nowhere else', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await _pumpPage(tester, client, const Settings());
      final l10n = _l10n(tester);

      expect(find.text(l10n.logout), findsOneWidget);
      final logout = find.descendant(
        of: find.byType(AppBar),
        matching: find.widgetWithText(TextButton, l10n.logout),
      );
      expect(logout, findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byIcon(Icons.logout_outlined),
        ),
        findsOneWidget,
      );
      // The app bar closes the settings instead of going back.
      expect(find.byType(CloseButton), findsOneWidget);
      expect(find.byType(BackButton), findsNothing);

      await tester.tap(logout);
      await tester.pumpAndSettle();

      expect(find.text(l10n.areYouSureYouWantToLogout), findsOneWidget);
    });

    testWidgets('the avatar opens the Profile Manager in the in-app '
        'webview', (tester) async {
      final client = await pumpLoggedInClient(tester);
      final router = await _pumpPage(
        tester,
        client,
        const Settings(),
        landings: ['/metal-connect/webview'],
      );

      await tester.tap(find.byType(TapToProfileManagerWidget));
      await tester.pumpAndSettle();

      expect(
        routerLocation(router).toString(),
        '/metal-connect/webview'
        '?url=https%3A%2F%2Fmetal.men%2Fprofile-manager'
        '&title=Profile+Manager',
      );
      expect(routerLocation(router).queryParameters, {
        'url': 'https://metal.men/profile-manager',
        'title': 'Profile Manager',
      });
      expect(launcher.launched, isEmpty);
    });

    testWidgets('offers no way to change the avatar or the name', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      await _pumpPage(tester, client, const Settings());

      // The profile has loaded: upstream shows its camera button from here.
      expect(find.text(fakeUserId), findsOneWidget);
      expect(find.byIcon(Icons.camera_alt_outlined), findsNothing);
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
      expect(find.byIcon(Icons.copy_outlined), findsNothing);

      // Tapping the name or the Matrix id does nothing.
      final before = FakeMatrixApi.calledEndpoints.length;
      for (final button in tester.widgetList<TextButton>(
        find.descendant(
          of: find.byKey(const Key('SettingsListViewContent')),
          matching: find.byWidgetPredicate((w) => w is TextButton),
        ),
      )) {
        button.onPressed!();
      }
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(Dialog), findsNothing);
      expect(FakeMatrixApi.calledEndpoints.length, before);
    });

    testWidgets('lists Theme, Profile, Notifications, Devices, Chat, '
        'Security, Help and Privacy, in that order', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await _pumpPage(tester, client, const Settings());
      final l10n = _l10n(tester);

      final titles = tester
          .widgetList<ListTile>(
            find.descendant(
              of: find.byKey(const Key('SettingsListViewContent')),
              matching: find.byType(ListTile),
            ),
          )
          .map((tile) => (tile.title! as Text).data)
          .where((title) => title != l10n.manageAccount)
          .toList();

      expect(titles, [
        l10n.changeTheme,
        'Profile',
        l10n.notifications,
        l10n.devices,
        l10n.chat,
        l10n.security,
        l10n.help,
        l10n.privacy,
      ]);
    });

    testWidgets('has no chat-backup switch, homeserver entry or About '
        'entry', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await _pumpPage(tester, client, const Settings());
      final l10n = _l10n(tester);

      expect(AppConfig.showAbout, isFalse);
      expect(find.text(l10n.chatBackup), findsNothing);
      expect(find.byIcon(Icons.backup_outlined), findsNothing);
      expect(find.byType(Switch), findsNothing);
      expect(find.byIcon(Icons.dns_outlined), findsNothing);
      expect(find.textContaining('fakeServer.notExisting'), findsOneWidget);
      expect(find.text(l10n.about), findsNothing);
      expect(find.byIcon(Icons.info_outline_rounded), findsNothing);
      // Phone width: the navigation rail belongs to tablets and the web.
      expect(find.byType(SpacesNavigationRail), findsNothing);
    });

    testWidgets('"Profile" goes to /rooms/settings/profile', (tester) async {
      final client = await pumpLoggedInClient(tester);
      final router = await _pumpPage(
        tester,
        client,
        const Settings(),
        landings: ['/rooms/settings/profile'],
      );

      await tester.tap(find.widgetWithText(ListTile, 'Profile'));
      await tester.pumpAndSettle();

      expect(routerLocation(router).toString(), '/rooms/settings/profile');
    });

    testWidgets('Help and Privacy open the METAL pages', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await _pumpPage(tester, client, const Settings());
      final l10n = _l10n(tester);

      await tester.tap(find.widgetWithText(ListTile, l10n.help));
      await tester.pump();
      expect(launcher.launched, [
        (
          'https://metal.men/connect-app-help',
          PreferredLaunchMode.platformDefault,
        ),
      ]);

      await tester.tap(find.widgetWithText(ListTile, l10n.privacy));
      await tester.pump();
      expect(launcher.urls, [
        'https://metal.men/connect-app-help',
        'https://metal.men/privacy-policy',
      ]);
    });

    testWidgets('ends with "Powered By Apexive", which opens apexive.com, '
        'and the app version', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await _pumpPage(tester, client, const Settings());

      final poweredBy = find.byType(PoweredByApexiveWidget);
      expect(
        find.descendant(of: poweredBy, matching: find.text('Powered By')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: poweredBy, matching: find.text('Apexive')),
        findsOneWidget,
      );

      // The version, with the build number and without the "-metal" suffix.
      expect(
        find.descendant(
          of: find.byType(AppVersion),
          matching: find.text('version 2.6.00019(3625)'),
        ),
        findsOneWidget,
      );
      expect(
        tester.getTopLeft(find.byType(AppVersion)).dy,
        greaterThan(tester.getBottomLeft(poweredBy).dy),
      );

      await tester.tap(find.text('Apexive'));
      await tester.pump();
      expect(launcher.launched, [
        ('https://apexive.com/', PreferredLaunchMode.externalApplication),
      ]);
    });
  });

  group('SET-3 Settings > Security', () {
    late FakeUrlLauncher launcher;
    late List<http.Request> requests;

    const resetPath = '/api/matrix/reset-password/$fakeUserId';
    const resetLink = 'https://login.metal.men/lo/reset?ticket=abc123';
    const failed =
        'Unable to reset password. Please try again later or contact support.';

    setUp(() {
      launcher = useFakeUrlLauncher();
      requests = [];
    });

    /// Mounts the page on a server that lets members change their password
    /// (the fake server's stock answer is that it does not).
    Future<GoRouter> pumpSecurity(
      WidgetTester tester, {
      bool? changePasswordEnabled = true,
    }) async {
      final client = await pumpLoggedInClient(tester);
      FakeMatrixApi.currentApi!.api['GET']![_capabilitiesRoute] = (_) => {
        'capabilities': {
          if (changePasswordEnabled != null)
            'm.change_password': {'enabled': changePasswordEnabled},
        },
      };
      return _pumpPage(
        tester,
        client,
        const SettingsSecurity(),
        landings: ['/rooms/settings/security/password'],
      );
    }

    /// Taps "Change password" with the METAL backend giving [answers].
    Future<void> tapChangePassword(
      WidgetTester tester,
      Map<String, http.Response> answers,
    ) => http.runWithClient(() async {
      await tester.tap(
        find.widgetWithText(ListTile, _l10n(tester).changePassword),
      );
      await pumpWithRequests(tester);
    }, () => _metalBackend(answers, requests));

    testWidgets('"Change password" opens the reset link the backend gives', (
      tester,
    ) async {
      final router = await pumpSecurity(tester);

      await tapChangePassword(tester, {
        resetPath: http.Response(resetLink, 200),
      });

      // One request, to the METAL backend, for the logged-in member.
      expect(requests, hasLength(1));
      expect(requests.single.method, 'GET');
      expect(
        requests.single.url.toString(),
        '$_metalApi/matrix/reset-password/$fakeUserId',
      );
      expect(
        requests.single.headers['Authorization'] ==
            'Bearer ${AppConfig.metalMatrixApiToken}',
        isTrue,
      );

      // The body of the answer is opened as it is.
      expect(launcher.launched, [
        (
          'https://login.metal.men/lo/reset?ticket=abc123',
          PreferredLaunchMode.platformDefault,
        ),
      ]);
      expect(find.text('Opening, please wait...'), findsOneWidget);
      expect(find.text(failed), findsNothing);
      // Not Matrix's own password form.
      expect(routerLocation(router).toString(), '/');
      expect(find.byType(TextField), findsNothing);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('when the backend refuses, nothing is opened and the member '
        'is told', (tester) async {
      final router = await pumpSecurity(tester);

      await tapChangePassword(tester, {
        resetPath: http.Response('{"error":"no such user"}', 500),
      });
      // The second snack bar waits for the first.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      expect(requests, hasLength(1));
      expect(launcher.launched, isEmpty);
      expect(find.text(failed), findsOneWidget);
      expect(routerLocation(router).toString(), '/');

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('when the link cannot be opened, the member is told', (
      tester,
    ) async {
      await pumpSecurity(tester);
      launcher.canLaunchResult = false;

      await tapChangePassword(tester, {
        resetPath: http.Response(resetLink, 200),
      });
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      expect(launcher.launched, isEmpty);
      expect(find.text(failed), findsOneWidget);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('the share-keys and device-key rows are hidden', (
      tester,
    ) async {
      await pumpSecurity(tester);
      final l10n = _l10n(tester);

      // The page has loaded.
      expect(find.text(l10n.changePassword), findsOneWidget);
      expect(find.text(l10n.blockedUsers), findsOneWidget);

      expect(find.text(l10n.shareKeysWith), findsNothing);
      expect(find.text(l10n.shareKeysWithDescription), findsNothing);
      expect(find.byWidgetPredicate((w) => w is DropdownButton), findsNothing);
      expect(find.text(l10n.yourPublicKey), findsNothing);
      expect(find.text(l10n.deviceIdentityKey), findsNothing);
      expect(find.byIcon(Icons.verified_user_outlined), findsNothing);
      expect(find.byIcon(Icons.mobile_friendly_outlined), findsNothing);
      expect(find.byIcon(Icons.vpn_key_outlined), findsNothing);
      expect(find.byType(SelectableText), findsNothing);
    });

    testWidgets('"Change password" is also there when the server does not '
        'say whether passwords can be changed', (tester) async {
      await pumpSecurity(tester, changePasswordEnabled: null);

      expect(find.text(_l10n(tester).changePassword), findsOneWidget);
    });

    testWidgets('"Change password" is hidden when the server says passwords '
        'cannot be changed (today)', (tester) async {
      await pumpSecurity(tester, changePasswordEnabled: false);
      final l10n = _l10n(tester);

      expect(find.text(l10n.blockedUsers), findsOneWidget);
      expect(find.text(l10n.changePassword), findsNothing);
    });
  });
}
