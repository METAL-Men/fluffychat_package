// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// With calls off (no LiveKit service URLs), a ring notification must never
// reach the callkit incoming-call UI.

import 'package:fluffychat/metal/utils/incoming_call_gate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('metalShouldShowIncomingCall', () {
    test('calls off: a ring notification does not show the incoming call', () {
      expect(
        metalShouldShowIncomingCall(
          isRingNotification: true,
          isMobile: true,
          callsAvailable: false,
        ),
        isFalse,
      );
    });

    test('calls on: a ring notification on mobile shows it', () {
      expect(
        metalShouldShowIncomingCall(
          isRingNotification: true,
          isMobile: true,
          callsAvailable: true,
        ),
        isTrue,
      );
    });

    test('non-ring or non-mobile never shows it, calls on or off', () {
      for (final on in [true, false]) {
        expect(
          metalShouldShowIncomingCall(
            isRingNotification: false,
            isMobile: true,
            callsAvailable: on,
          ),
          isFalse,
        );
        expect(
          metalShouldShowIncomingCall(
            isRingNotification: true,
            isMobile: false,
            callsAvailable: on,
          ),
          isFalse,
        );
      }
    });
  });
}
