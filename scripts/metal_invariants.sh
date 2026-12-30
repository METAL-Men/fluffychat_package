#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026-Present METAL Men LLC
#
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# METAL FluffyChat fork L1 invariant checks (fast source greps).
#
# Usage (from the fork repo root):  bash scripts/metal_invariants.sh
#
# Prints "ok <check>" or "FAIL <check>: <detail>" per check; exits 1 if any
# check fails. CRLF files are handled (\r is stripped before matching).
# Lines whose first non-space chars are // or /// do not count as code for
# the CFG-4 and CFG-22 checks.
# The LIST checks use code_lines, which also ignores /* ... */ blocks and
# lines starting with *.
# Map rows covered: CFG-3 CFG-4 CFG-22 CHAT-7 (chat part) LIST-3 LIST-5 LIST-6,
# plus the brief's setting_keys and app_config checks (CFG-6, CFG-5 pinned
# again at source level).

FAILED=0
ok()   { echo "ok $1"; }
fail() { echo "FAIL $1: $2"; FAILED=1; }

# code FILE: file content, CR stripped, full-line // comments removed
code() { tr -d '\r' < "$1" | grep -vE '^[[:space:]]*//'; }

# check_has NAME FILE STRING   (string must appear on a non-comment line)
check_has() {
  if [ ! -f "$2" ]; then fail "$1" "missing file $2"
  elif code "$2" | grep -qF -- "$3"; then ok "$1"
  else fail "$1" "'$3' not found in $2"; fi
}

# code_lines FILE...: print "FILE:LINENO:text" for non-comment lines
# (/* ... */ blocks and lines starting with //, /// or * are left out).
code_lines() {
  local f
  for f in "$@"; do
    # YAML has no /* */ comments, and globs like lib/*.arb would open one.
    case "$f" in *.yaml|*.yml)
      tr -d '\r' < "$f" | awk -v F="$f" '{ print F ":" NR ":" $0 }'; continue ;;
    esac
    tr -d '\r' < "$f" | awk -v F="$f" '
      {
        line = $0
        if (inblock) {
          if (index(line, "*/")) { inblock = 0; line = substr(line, index(line, "*/") + 2) }
          else next
        }
        t = line; sub(/^[ \t]+/, "", t)
        if (t ~ /^(\/\/|\*)/) next
        while ((s = index(line, "/*")) > 0) {
          rest = substr(line, s + 2)
          e = index(rest, "*/")
          if (e > 0) line = substr(line, 1, s - 1) substr(rest, e + 2)
          else { line = substr(line, 1, s - 1); inblock = 1; break }
        }
        print F ":" NR ":" line
      }'
  done
}

# check_absent NAME STRING FILE...: string absent from non-comment code
check_absent() {
  local name="$1" pat="$2"; shift 2
  local hits f
  if [ $# -eq 0 ]; then fail "$name" "no files to search (empty file list)"; return; fi
  for f in "$@"; do
    [ -f "$f" ] || { fail "$name" "missing file $f"; return; }
  done
  hits=$(code_lines "$@" | grep -F -- "$pat" | head -3)
  if [ -z "$hits" ]; then ok "$name"; else fail "$name" "found '$pat': $(echo "$hits" | tr '\n' ' ')"; fi
}

# check_code_has NAME FILE STRING: string present in non-comment code
check_code_has() {
  if [ ! -f "$2" ]; then fail "$1" "missing file $2"
  elif code_lines "$2" | grep -qF -- "$3"; then ok "$1"
  else fail "$1" "'$3' not found in $2"; fi
}

BP=lib/utils/notifications/background_push.dart
FCM=lib/utils/notifications/fcm.dart
PH=lib/utils/notifications/push_helper.dart
SK=lib/config/setting_keys.dart
AC=lib/config/app_config.dart

# CFG-3: pusher registration shape and format source
check_has "CFG-3 .data_message suffix" "$BP" "'.data_message'"
check_has "CFG-3 data_message key" "$BP" "'data_message':"
check_has "CFG-3 pusher format from setting" "$BP" "AppSettings.pushNotificationsPusherFormat.value"

# CFG-4: Firebase push switched on
# (since 2.12.1 upstream swaps lib/utils/notifications/fcm.dart, a stub without
# Google services, for scripts/firebase/fcm.dart; METAL commits the real one)
check_has "CFG-4 FcmSharedIsolate exported" "$FCM" "export 'package:fcm_shared_isolate/fcm_shared_isolate.dart';"
check_has "CFG-4 fcmEnabled = true" "$FCM" "const fcmEnabled = true;"
check_has "CFG-4 background_push uses fcm.dart" "$BP" "import 'package:fluffychat/utils/notifications/fcm.dart';"
check_has "CFG-4 firebaseEnabled = fcmEnabled" "$BP" "bool firebaseEnabled = fcmEnabled;"
if [ ! -f "$BP" ]; then fail "CFG-4 no GOOGLE_SERVICES markers" "missing file $BP"
elif tr -d '\r' < "$BP" | grep -qF "<GOOGLE_SERVICES>"; then
  fail "CFG-4 no GOOGLE_SERVICES markers" "marker found in $BP"
else ok "CFG-4 no GOOGLE_SERVICES markers"; fi

# setting_keys: native OIDC off
if [ -f "$SK" ] && code "$SK" | grep -E "enableMatrixNativeOIDC<bool>\(.*, *false\)" >/dev/null; then
  ok "enableMatrixNativeOIDC default false"
else fail "enableMatrixNativeOIDC default false" "enableMatrixNativeOIDC<bool>(..., false) not found in $SK"; fi

# CFG-23: soft logout off, so no refresh tokens are requested (as in 2.8)
if [ -f "$SK" ] && code "$SK" | grep -E "enableSoftLogout<bool>\(.*, *false\)" >/dev/null; then
  ok "CFG-23 enableSoftLogout default false"
else fail "CFG-23 enableSoftLogout default false" "enableSoftLogout<bool>(..., false) not found in $SK"; fi

# CFG-22: fallbackLiveKitInstance defaults to '' (skipped while absent)
if [ ! -f "$SK" ]; then
  fail "CFG-22 fallbackLiveKitInstance empty" "missing file $SK"
elif code "$SK" | grep -qF "fallbackLiveKitInstance"; then
  if code "$SK" | tr '\n' ' ' | grep -Eq "fallbackLiveKitInstance<String>\([^)]*, *'' *,? *\)"; then
    ok "CFG-22 fallbackLiveKitInstance empty"
  else fail "CFG-22 fallbackLiveKitInstance empty" "default is not '' in $SK"; fi
else
  echo "ok CFG-22 fallbackLiveKitInstance (skipped: symbol absent)"
fi

# CHAT-7: font size is applied once. Under lib/pages/chat, fontSizeFactor only
# in chat_event_list and input_bar; never under lib/pages/chat/events.
bad=""
for f in $(grep -rlF "fontSizeFactor" lib/pages/chat 2>/dev/null | sort); do
  case "$f" in
    lib/pages/chat/chat_event_list.dart|lib/pages/chat/input_bar.dart) ;;
    *) bad="$bad $f" ;;
  esac
done
if [ -z "$bad" ]; then ok "CHAT-7 fontSizeFactor allowlist (pages/chat)"
else fail "CHAT-7 fontSizeFactor allowlist (pages/chat)" "unexpected files:$bad"; fi
for f in lib/pages/chat/chat_event_list.dart lib/pages/chat/input_bar.dart; do
  check_has "CHAT-7 fontSizeFactor in $(basename "$f")" "$f" "AppSettings.fontSizeFactor.value"
done

# LIST-5: the chat list never shows upstream's "app has been updated" popup.
# (lib/utils/show_update_snackbar.dart itself stays, as upstream has it.)
CHATLIST=lib/pages/chat_list/chat_list.dart
check_absent "LIST-5 show_update_snackbar import" "show_update_snackbar" "$CHATLIST"
check_absent "LIST-5 update-popup" "UpdateNotifier" "$CHATLIST"
check_absent "LIST-5 showUpdateDialog" "showUpdateDialog" "$CHATLIST"
check_absent "LIST-5 showUpdateSnackBar" "showUpdateSnackBar" "$CHATLIST"

# LIST-6: unverified-devices warning stays disabled (code must not reference it)
check_absent "LIST-6 unverified-devices-warning" "oneOfYourDevicesIsNotVerified" "$CHATLIST"
check_absent "LIST-6 unverified-devices-check" "deviceKeys.values" "$CHATLIST"

# LIST-3: the chat list row and the space view's row use METAL's UnreadBubble. Since
# one-layer batch B that is the fork file itself, so both import it by package
# path, and the file must still be METAL's (one size, onSurface dot).
UB=lib/pages/chat_list/unread_bubble.dart
for f in lib/pages/chat_list/chat_list_item.dart lib/pages/chat_list/space_list_item.dart; do
  check_code_has "LIST-3 unread_bubble import in $(basename "$f")" "$f" \
    "import 'package:fluffychat/pages/chat_list/unread_bubble.dart';"
done
check_code_has "LIST-3 UnreadBubble.bubbleSize" "$UB" "static const double bubbleSize = 20.0;"
check_code_has "LIST-3 UnreadBubble onSurface" "$UB" "theme.colorScheme.onSurface"
check_absent "LIST-3 UnreadBubble no upstream sizes" "unreadBubbleSize" "$UB"

# app_config: no encryption
check_has "canEncrypt = false" "$AC" "canEncrypt = false"

# No way around canEncrypt (one-layer batch D): the chat ⋮ menu offers
# "Encryption" only if it is on, and a DM started from the member dialog is
# encrypted only if it is on.
check_code_has "CHAT-11 Encryption menu entry behind canEncrypt"   lib/widgets/chat_settings_popup_menu.dart "if (AppConfig.canEncrypt)"
check_code_has "CHAT-25 DM from the member dialog follows canEncrypt"   lib/widgets/adaptive_dialogs/user_dialog.dart "enableEncryption: AppConfig.canEncrypt,"

# Members cannot create spaces (AppConfig.canCreateNewSpace): every way to
# /rooms/newspace must be behind the switch within the 16 lines above it. The
# route itself is closed by the app (AppConfig.restrictedPaths).
check_code_has "SPACE-1 canCreateNewSpace = false" "$AC" "static bool canCreateNewSpace = false;"
check_code_has "SPACE-1 newspace is a restricted path" "$AC" "restrictedPaths = <String>['newspace'];"
bad=$(grep -rnF "/rooms/newspace" lib --include=*.dart | tr -d '\r' | while IFS=: read -r f n _; do
    s=$((n - 16)); [ "$s" -lt 1 ] && s=1
    sed -n "${s},${n}p" "$f" | tr -d '\r' | grep -q 'AppConfig.canCreateNewSpace' || echo "$f:$n"
  done || true)
if [ -z "$bad" ]; then ok "SPACE-1 every link to newspace is behind canCreateNewSpace"
else fail "SPACE-1 every link to newspace is behind canCreateNewSpace" "$bad"; fi

# Post-login route: with encryption off, no login path may go to /backup
# (the "Set up chat backup" screen). Every one goes through
# metalPostLoginRoute(); only the route table and Settings use '/backup'.
bad=$(grep -rnE "(go|push)\((\"|')/backup" lib --include=*.dart | tr -d '\r' \
  | grep -vE '^lib/(config/routes\.dart|pages/settings/|metal/utils/post_login_route\.dart)' || true)
if [ -z "$bad" ]; then ok "post-login route: no direct go('/backup')"
else fail "post-login route: no direct go('/backup')" "use metalPostLoginRoute():
$bad"; fi
for f in lib/pages/login/login.dart lib/utils/sign_in_flows/check_homeserver.dart lib/pages/intro/intro_page_presenter.dart lib/widgets/matrix.dart; do
  check_code_has "post-login route: $(basename "$f") uses metalPostLoginRoute" "$f" "metalPostLoginRoute()"
done

# Only FluffyChatApp's own Matrix listens to the clients. Every other Matrix
# construction (the metalAppShell outer one, dialog wrappers) is passive, or
# the clients' events (logout, UIA, key verification, push) are handled twice.
# A construction counts as passive if `listensToClients: false` appears within
# its next 8 lines (the arguments come before `child:`).
bad=$(grep -rnE '(^|[^A-Za-z0-9_.])Matrix\(' lib --include=*.dart | tr -d '\r'   | grep -vE '^lib/(widgets/fluffy_chat_app|widgets/matrix)\.dart:' | while IFS=: read -r f n _; do
    sed -n "${n},$((n + 8))p" "$f" | tr -d '\r' | grep -q 'listensToClients: false' || echo "$f:$n"
  done || true)
if [ -z "$bad" ]; then ok "Matrix constructions outside FluffyChatApp are passive"
else fail "Matrix constructions outside FluffyChatApp are passive" "add listensToClients: false:
$bad"; fi

# Calls are off: a ring-type RTC push must go through the METAL gate before
# it can reach callkit, or Accept crashes once the app manifest removes the
# call permissions (startForeground phoneCall type, Android 14+).
check_code_has "CALLS-1 push_helper imports the incoming-call gate" "$PH" "import 'package:fluffychat/metal/utils/incoming_call_gate.dart';"
check_code_has "CALLS-1 push_helper gates the ring on metalShouldShowIncomingCall" "$PH" "if (metalShouldShowIncomingCall("
check_code_has "CALLS-1 push_helper asks metalCallsAvailable" "$PH" "callsAvailable: await metalCallsAvailable(client),"

check_code_has "CALLS-2 switch ships off (flip only with the app manifest call permissions)" lib/metal/utils/incoming_call_gate.dart "const bool kMetalCallsPermissionsPresent = false;"
check_code_has "CALLS-2 gate ANDs the switch" lib/metal/utils/incoming_call_gate.dart "if (!permissionsPresent) return false;"
check_code_has "CALLS-2 call button uses the gate" lib/pages/chat/chat.dart "if (!await metalCallsAvailable(room.client)) return;"
check_code_has "CALLS-2 join button gated on supportLiveKitCalls" lib/pages/chat/chat_view.dart "if (hasActiveGroupCall && controller.supportLiveKitCalls)"
check_code_has "CALLS-2 callkit startCall guarded in call_view_model" lib/pages/call/call_view_model.dart "if (PlatformInfos.isMobile && kMetalCallsPermissionsPresent) {"
check_code_has "CALLS-1 ring-ignored branch kept" "$PH" "Logs().i('Push helper: ring ignored, calls are off.');"
check_code_has "PUSH-FG foreground notification title is the METAL app name" lib/utils/start_push_foreground_service.dart "notificationTitle: AppConfig.applicationName,"
if grep -q "notificationTitle: 'FluffyChat'" lib/utils/start_push_foreground_service.dart; then fail "PUSH-FG no literal FluffyChat foreground title" "lib/utils/start_push_foreground_service.dart"; else ok "PUSH-FG no literal FluffyChat foreground title"; fi
check_code_has "CALLS-2 chat ?action=call gated" lib/pages/chat/chat.dart "if (widget.action == 'call' && await metalCallsAvailable(room.client))"
check_code_has "CALLS-2 web/desktop ring dialog gated" lib/utils/notifications/show_local_notification.dart "kMetalCallsPermissionsPresent) {"
# Only one place may start callkit's incoming-call UI, and only behind the gate.
bad=$(grep -rnE "_showIncomingCall\(|FlutterCallkitIncoming\.(startCall|showCallkitIncoming)" lib --include=*.dart | tr -d '\r' \
  | grep -vE '^lib/(utils/notifications/push_helper|pages/call/call_view_model)\.dart:' || true)
if [ -z "$bad" ]; then ok "CALLS-2 no other callkit entry point"
else fail "CALLS-2 no other callkit entry point" "gate it on kMetalCallsPermissionsPresent:
$bad"; fi


# The fork is consumed as a git dependency, so every generated localization
# file that l10n.dart imports must be committed (lib/l10n/*.dart is ignored,
# so a newly added upstream locale is easy to miss: l10n_la.dart in 2.11.6).
missing=""
for f in $(grep -oE "^import 'l10n_[A-Za-z_]+\.dart'" lib/l10n/l10n.dart | tr -d '\r' | sed -E "s/import '(.*)'/\1/"); do
  git ls-files --error-unmatch "lib/l10n/$f" >/dev/null 2>&1 || missing="$missing lib/l10n/$f"
done
if [ -z "$missing" ]; then ok "L10N every locale l10n.dart imports is committed"
else fail "L10N every locale l10n.dart imports is committed" "git add -f$missing"; fi

# iOS keeps the database and its keychain key in METAL's app group; upstream's
# group.im.fluffychat.app is not in METAL's entitlements (black screen on 2.11.6).
check_code_has "IOS-GROUP AppConfig names METAL's app group" lib/config/app_config.dart "static const String iosAppGroupId = 'group.men.metal.connect';"
bad=$(grep -rn "'group\.im\.fluffychat\.app'" lib --include=*.dart || true)
if [ -z "$bad" ]; then ok "IOS-GROUP no upstream app group literal"
else fail "IOS-GROUP no upstream app group literal" "use AppConfig.iosAppGroupId:
$bad"; fi

check_code_has "ENC-1 unverified-devices notice hidden while canEncrypt is off" lib/pages/chat/encryption_info.dart "if (!AppConfig.canEncrypt || !room.encrypted) return 0;"
check_code_has "CI-FCM test app pins the Firebase BoM for fcm_shared_isolate" android/app/build.gradle.kts 'implementation(platform("com.google.firebase:firebase-bom:'
check_code_has "CI-SDK test app raises plugins below compileSdk 34" android/build.gradle.kts 'library.compileSdk = 36'
check_code_has "CI-CLIENTS each integration test disposes the app's clients" integration_test/mobile_test.dart 'await disposeAppClients();'
check_code_has "CI-TIMEOUT integration tests have a per-test timeout" integration_test/mobile_test.dart 'binding.defaultTestTimeout = const Timeout('
check_code_has "CI-LOG integration step lines stream live" .github/workflows/metal_ci.yaml 'flutter test integration_test/mobile_test.dart --reporter expanded'
check_code_has "CI-INVITES CI lifts the per-user invite rate limit" scripts/metal_relax_synapse_limits.sh 'rc_invites:'
check_code_has "CI-LIMITS METAL CI lifts Synapse's rate limits" .github/workflows/metal_ci.yaml 'run: bash scripts/metal_relax_synapse_limits.sh'
check_code_has "CI-LIMITS upstream's integration job lifts them too" .github/workflows/integrate.yaml 'run: bash scripts/metal_relax_synapse_limits.sh'
check_code_has "CI-CMAKE the Windows build accepts firebase_core's old CMake minimum" .github/workflows/integrate.yaml "CMAKE_POLICY_VERSION_MINIMUM: '3.5'"
check_code_has "CI-TAP taps wait until the target is hit-testable" integration_test/utils/fluffy_chat_tester.dart 'await _waitUntilHitTestable(finder); // METAL'
check_code_has "CI-MACOS macOS Podfile is committed" macos/Podfile "flutter_install_all_macos_pods File.dirname(File.realpath(__FILE__))"
check_absent "CI-MACOS macOS Podfile has no RunnerTests target" "target 'RunnerTests'" macos/Podfile
check_code_has "INVITE-1 the invite confirmation checks the page is mounted" lib/pages/invitation_selection/invitation_selection.dart 'if (!mounted) return;'
check_code_has "CI-DUMP a timed-out wait prints the screen" integration_test/utils/fluffy_chat_tester.dart 'dumpScreen(); // METAL'
check_code_has "CI-L10N-KEEP keys of removed upstream UI pass the unused-key check" .github/workflows/integrate.yaml "sweeper check --keep"
check_code_has "CI-GOLDEN upstream's App Store goldens are skipped" .github/workflows/integrate.yaml "! -path 'test/screenshots/*'"

exit $FAILED
