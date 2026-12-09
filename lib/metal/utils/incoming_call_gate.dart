// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/utils/matrix_live_kit_calls/matrix_live_kit_call.dart';
// ignore: depend_on_referenced_packages
import 'package:matrix/matrix.dart';

/// METAL: whether a push notification may open the native incoming-call UI
/// (flutter_callkit_incoming).
///
/// Calls are off in METAL Connect: the homeserver advertises no rtc_foci, so
/// the chat page hides the call button. The app's Android manifest also
/// removes the callkit plugin's call permissions, so showing the incoming-call
/// UI would crash on Accept (startForeground with the phoneCall type).
///
/// [callsAvailable] must come from the same check the call button uses:
/// `Client.getLiveKitServiceUrls()` returning a non-empty list.
bool metalShouldShowIncomingCall({
  required bool isRingNotification,
  required bool isMobile,
  required bool callsAvailable,
}) => isRingNotification && isMobile && callsAvailable;

/// Same gate as the chat page's call button. Any failure counts as "calls
/// off": a missed incoming-call screen is harmless, a crash on Accept is not.
Future<bool> metalCallsAvailable(Client client) async {
  try {
    final urls = await client.getLiveKitServiceUrls().timeout(
      const Duration(seconds: 5),
    );
    return urls.isNotEmpty;
  } catch (_) {
    return false;
  }
}
