// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:fluffychat/metal/utils/auth0_logout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AUTH-LOGOUT web logout ends the Auth0 session', () {
    test('the logout URL is Auth0 /v2/logout on login.metal.men', () {
      expect(
        metalAuth0LogoutUri().toString(),
        'https://login.metal.men/v2/logout',
      );
    });

    test('on web, one request goes to the logout URL', () async {
      final sent = <Uri>[];
      await metalEndAuth0Session(
        isWeb: true,
        send: (uri) async => sent.add(uri),
      );
      expect(sent, [metalAuth0LogoutUri()]);
    });

    test('off web, nothing is sent', () async {
      final sent = <Uri>[];
      await metalEndAuth0Session(
        isWeb: false,
        send: (uri) async => sent.add(uri),
      );
      expect(sent, isEmpty);
    });

    test('a failed request does not stop the logout', () async {
      await expectLater(
        metalEndAuth0Session(
          isWeb: true,
          send: (_) async => throw Exception('network down'),
        ),
        completes,
      );
    });

    test(
      'a request that never answers is given up after the timeout',
      () async {
        final never = Completer<void>();
        await expectLater(
          metalEndAuth0Session(
            isWeb: true,
            send: (_) => never.future,
            timeout: const Duration(milliseconds: 50),
          ),
          completes,
        );
      },
    );
  });
}
