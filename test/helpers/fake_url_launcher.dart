// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Test harness: stands in for the platform's URL launcher, so a test can read
// which address the app tried to open.

import 'package:flutter_test/flutter_test.dart';
// These packages come in through url_launcher.
// ignore_for_file: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

/// Records every URL handed to `url_launcher`, with its launch mode, and
/// opens nothing.
class FakeUrlLauncher extends UrlLauncherPlatform
    with MockPlatformInterfaceMixin {
  /// What was opened, oldest first.
  final launched = <(String, PreferredLaunchMode)>[];

  /// The addresses alone.
  List<String> get urls => [for (final (url, _) in launched) url];

  /// What `canLaunchUrl` answers.
  bool canLaunchResult = true;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> canLaunch(String url) async => canLaunchResult;

  @override
  Future<bool> supportsMode(PreferredLaunchMode mode) async => true;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launched.add((url, options.mode));
    return true;
  }
}

/// Installs a [FakeUrlLauncher] for the current test and puts the previous
/// launcher back when the test ends.
FakeUrlLauncher useFakeUrlLauncher() {
  final previous = UrlLauncherPlatform.instance;
  final launcher = FakeUrlLauncher();
  UrlLauncherPlatform.instance = launcher;
  addTearDown(() => UrlLauncherPlatform.instance = previous);
  return launcher;
}
