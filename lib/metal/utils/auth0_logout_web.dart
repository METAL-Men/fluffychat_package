// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:js_interop';

@JS('fetch')
external JSPromise<JSAny?> _fetch(JSString url, JSAny init);

/// Sends the logout request with the browser's cookies.
///
/// connect.metal.men and login.metal.men are the same site, so the Auth0
/// session cookie goes with the request and Auth0 ends that session. A
/// no-cors request needs no CORS setup on Auth0; its response is opaque,
/// which is fine because nothing is read from it. keepalive lets the request
/// finish even if the page navigates right after logout.
Future<void> sendAuth0LogoutRequest(Uri uri) async {
  final init = <String, Object>{
    'mode': 'no-cors',
    'credentials': 'include',
    'keepalive': true,
  }.jsify()!;
  await _fetch(uri.toString().toJS, init).toDart;
}
