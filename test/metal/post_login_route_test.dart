// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// These packages come in through the fluffychat dependency.
// ignore_for_file: depend_on_referenced_packages

// After a fresh login, METAL members must not land on the "Set up chat
// backup" screen: encryption is off (AppConfig.canEncrypt == false), so there
// is nothing to back up. Drives the real path: MatrixState.getLoginClient()
// and the logged-in callback it registers, which navigates through the static
// FluffyChatApp.router.

import 'dart:io';

import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/metal/utils/post_login_route.dart';
import 'package:fluffychat/widgets/fluffy_chat_app.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matrix/matrix.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import '../helpers/pump_matrix.dart';

/// Where the real client database and file cache go: a temp directory.
class _TempDirs extends PathProviderPlatform with MockPlatformInterfaceMixin {
  _TempDirs(this.path);
  final String path;

  @override
  Future<String?> getTemporaryPath() async => path;
  @override
  Future<String?> getApplicationSupportPath() async => path;
  @override
  Future<String?> getLibraryPath() async => path;
  @override
  Future<String?> getApplicationCachePath() async => path;
}

void main() {
  setUp(() => FluffyChatApp.router.go('/'));
  tearDown(() => FluffyChatApp.router.go('/'));

  Uri location() => FluffyChatApp.router.routeInformationProvider.value.uri;

  void useTempDirs() {
    final dir = Directory.systemTemp.createTempSync('metal_login_test');
    PathProviderPlatform.instance = _TempDirs(dir.path);
    addTearDown(() {
      try {
        dir.deleteSync(recursive: true);
      } on FileSystemException {
        // The database file may still be open on Windows.
      }
    });
  }

  void setCanEncrypt(bool value) {
    final before = AppConfig.canEncrypt;
    addTearDown(() => AppConfig.canEncrypt = before);
    AppConfig.canEncrypt = value;
  }

  /// Logs a fresh login candidate in, from an empty client list, and returns
  /// where the app went.
  Future<String> loginAndGetPath(WidgetTester tester) async {
    useTempDirs();
    final context = await pumpMatrix(tester, <Client>[]);
    final matrix = Matrix.of(context);

    final candidate = (await tester.runAsync(matrix.getLoginClient))!;
    addTearDown(() => candidate.dispose(closeDatabase: true));

    candidate.onLoginStateChanged.add(LoginState.loggedIn);
    await pumpWithRequests(tester);

    return location().path;
  }

  group('metalPostLoginRoute', () {
    test('encryption off: the default logged-in route', () {
      final before = AppConfig.canEncrypt;
      addTearDown(() => AppConfig.canEncrypt = before);
      AppConfig.canEncrypt = false;
      expect(metalPostLoginRoute(), AppConfig.defaultRoutePath);
    });

    test('encryption on: /backup, as upstream', () {
      final before = AppConfig.canEncrypt;
      addTearDown(() => AppConfig.canEncrypt = before);
      AppConfig.canEncrypt = true;
      expect(metalPostLoginRoute(), '/backup');
    });
  });

  testWidgetsThenUnmount('login with encryption off goes to the default route, '
      'not /backup', (tester) async {
    setCanEncrypt(false);
    expect(await loginAndGetPath(tester), AppConfig.defaultRoutePath);
  });

  testWidgetsThenUnmount('login with encryption on still goes to /backup '
      '(upstream behaviour)', (tester) async {
    setCanEncrypt(true);
    expect(await loginAndGetPath(tester), '/backup');
  });

  // The state of a fresh install and of every app restart: Matrix holds one
  // logged-out client, so getLoginClient() hands that client back and
  // registers no callback. The login pages navigate themselves, through
  // metalPostLoginRoute() (checked by scripts/metal_invariants.sh).
  testWidgetsThenUnmount('with a logged-out client in the list, getLoginClient '
      'returns it and Matrix itself does not navigate', (tester) async {
    setCanEncrypt(false);
    final loggedOut = await pumpLoggedInClient(tester);
    await tester.runAsync(loggedOut.logout);
    expect(loggedOut.isLogged(), isFalse);
    final context = await pumpMatrix(tester, [loggedOut]);

    final client = (await tester.runAsync(Matrix.of(context).getLoginClient))!;
    expect(client, same(loggedOut));

    // Logging in must not make Matrix navigate: the page that logged in does.
    expect(location().path, '/');
    loggedOut.onLoginStateChanged.add(LoginState.loggedIn);
    await pumpWithRequests(tester);
    expect(location().path, '/');
  });
}
