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
  /// Logs a fresh login candidate in and returns where the app went.
  Future<String> loginAndGetPath(WidgetTester tester) async {
    final dir = Directory.systemTemp.createTempSync('metal_login_test');
    PathProviderPlatform.instance = _TempDirs(dir.path);
    addTearDown(() {
      try {
        dir.deleteSync(recursive: true);
      } on FileSystemException {
        // The database file may still be open on Windows.
      }
    });

    final context = await pumpMatrix(tester, <Client>[]);
    final matrix = Matrix.of(context);

    final candidate = (await tester.runAsync(matrix.getLoginClient))!;
    addTearDown(candidate.dispose);
    FluffyChatApp.router.go('/');

    candidate.onLoginStateChanged.add(LoginState.loggedIn);
    await pumpWithRequests(tester);

    return FluffyChatApp.router.routeInformationProvider.value.uri.path;
  }

  testWidgetsThenUnmount('login with encryption off goes to the default route, '
      'not /backup', (tester) async {
    final canEncrypt = AppConfig.canEncrypt;
    addTearDown(() => AppConfig.canEncrypt = canEncrypt);
    AppConfig.canEncrypt = false;

    final path = await loginAndGetPath(tester);

    expect(path, isNot('/backup'));
    expect(path, AppConfig.defaultRoutePath);
  });

  testWidgetsThenUnmount('login with encryption on still goes to /backup '
      '(upstream behaviour)', (tester) async {
    final canEncrypt = AppConfig.canEncrypt;
    addTearDown(() => AppConfig.canEncrypt = canEncrypt);
    AppConfig.canEncrypt = true;

    expect(await loginAndGetPath(tester), '/backup');
  });
}
