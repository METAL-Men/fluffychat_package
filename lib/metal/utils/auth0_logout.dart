// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/config/app_config.dart';
import 'package:flutter/foundation.dart';
import 'package:matrix/matrix.dart' show Logs;

import 'auth0_logout_stub.dart'
    if (dart.library.js_interop) 'auth0_logout_web.dart'
    as platform;

/// Auth0's logout endpoint on METAL's custom domain. It has no `returnTo`:
/// the request only ends the session, and the app stays where it is.
Uri metalAuth0LogoutUri() => Uri.https(AppConfig.auth0Domain, '/v2/logout');

/// Ends the browser's Auth0 session after a Matrix logout on web.
///
/// Signing in goes Synapse -> Auth0, and Auth0 keeps its own session in the
/// browser. Without this, the next sign-in on web reuses the last account
/// instead of letting the member pick or enter one. On mobile the login runs
/// in an in-app webview, so there is nothing to do here.
///
/// Never throws: a failed or slow request must not hold up the logout.
Future<void> metalEndAuth0Session({
  bool isWeb = kIsWeb,
  Future<void> Function(Uri uri)? send,
  Duration timeout = const Duration(seconds: 5),
}) async {
  if (!isWeb) return;
  try {
    await (send ?? platform.sendAuth0LogoutRequest)(
      metalAuth0LogoutUri(),
    ).timeout(timeout);
  } catch (e, s) {
    Logs().w('Could not end the Auth0 session', e, s);
  }
}
