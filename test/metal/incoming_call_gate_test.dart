// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// With calls off, a ring notification must never reach the callkit
// incoming-call UI, and the single static switch beats the homeserver.

// matrix comes in through the fluffychat dependency.
// ignore_for_file: depend_on_referenced_packages

import 'package:fluffychat/metal/utils/incoming_call_gate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matrix/matrix.dart';

class _FakeClient implements Client {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('the static switch ships off (manifest drops the call permissions)', () {
    expect(kMetalCallsPermissionsPresent, isFalse);
  });

  group('metalShouldShowIncomingCall', () {
    test('calls off: a ring does not show the incoming call', () {
      expect(
        metalShouldShowIncomingCall(
          isRingNotification: true,
          callsAvailable: false,
        ),
        isFalse,
      );
    });

    test('calls on: a ring shows it; a non-ring never does', () {
      expect(
        metalShouldShowIncomingCall(
          isRingNotification: true,
          callsAvailable: true,
        ),
        isTrue,
      );
      expect(
        metalShouldShowIncomingCall(
          isRingNotification: false,
          callsAvailable: true,
        ),
        isFalse,
      );
    });
  });

  group('metalCallsAvailable', () {
    // The gate never touches the client when loadUrls is injected.
    final client = _FakeClient();

    test('urls and switch on: true', () async {
      expect(
        await metalCallsAvailable(
          client,
          permissionsPresent: true,
          loadUrls: () async => ['https://lk.example'],
        ),
        isTrue,
      );
    });

    test('empty list: false', () async {
      expect(
        await metalCallsAvailable(
          client,
          permissionsPresent: true,
          loadUrls: () async => [],
        ),
        isFalse,
      );
    });

    test('throw: false', () async {
      expect(
        await metalCallsAvailable(
          client,
          permissionsPresent: true,
          loadUrls: () async => throw Exception('offline'),
        ),
        isFalse,
      );
    });

    test('timeout: false', () async {
      expect(
        await metalCallsAvailable(
          client,
          permissionsPresent: true,
          timeout: const Duration(milliseconds: 20),
          loadUrls: () => Future.delayed(
            const Duration(seconds: 1),
            () => ['https://lk.example'],
          ),
        ),
        isFalse,
      );
    });

    test('switch off wins even when the homeserver advertises urls', () async {
      expect(
        await metalCallsAvailable(
          client,
          permissionsPresent: false,
          loadUrls: () async => ['https://lk.example'],
        ),
        isFalse,
      );
    });

    test('default switch value is off', () async {
      expect(
        await metalCallsAvailable(
          client,
          loadUrls: () async => ['https://lk.example'],
        ),
        isFalse,
      );
    });
  });
}
