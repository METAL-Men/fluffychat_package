// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/utils/matrix_live_kit_calls/matrix_live_kit_call.dart';
// matrix comes in through the fluffychat dependency.
// ignore: depend_on_referenced_packages
import 'package:matrix/matrix.dart';

/// METAL: the one static switch for calls.
///
/// The METAL Connect app removes flutter_callkit_incoming's call permissions
/// from its Android manifest (USE_FULL_SCREEN_INTENT,
/// FOREGROUND_SERVICE_PHONE_CALL/CAMERA/MICROPHONE, MANAGE_OWN_CALLS) because
/// Google Play only allows them for calling apps. Without them callkit's
/// startForeground throws on Android 14+.
///
/// Flip this to true ONLY together with re-adding those permissions to the
/// app's manifest. While false, the call button, the join button, the
/// incoming-call push and the callkit startCall path are all off, whatever
/// the homeserver advertises.
const bool kMetalCallsPermissionsPresent = false;

/// METAL: whether calls are available: the permissions switch above AND the
/// same homeserver check the call button always used (a non-empty
/// `Client.getLiveKitServiceUrls()`). Any failure or timeout counts as "calls
/// off": a missed call screen is harmless, a crash on Accept is not.
///
/// [loadUrls], [permissionsPresent] and [timeout] exist for tests.
Future<bool> metalCallsAvailable(
  Client client, {
  Future<List<String>> Function()? loadUrls,
  bool permissionsPresent = kMetalCallsPermissionsPresent,
  Duration timeout = const Duration(seconds: 5),
}) async {
  if (!permissionsPresent) return false;
  try {
    final urls = await (loadUrls?.call() ?? client.getLiveKitServiceUrls())
        .timeout(timeout);
    return urls.isNotEmpty;
  } catch (_) {
    return false;
  }
}

/// METAL: whether a push notification may open the native incoming-call UI
/// (flutter_callkit_incoming). [callsAvailable] comes from
/// [metalCallsAvailable]. The mobile check stays at the call site.
bool metalShouldShowIncomingCall({
  required bool isRingNotification,
  required bool callsAvailable,
}) => isRingNotification && callsAvailable;
