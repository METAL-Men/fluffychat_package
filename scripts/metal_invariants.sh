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
# Map rows covered: CFG-3 CFG-4 CFG-22 CHAT-7 (chat part), plus the brief's
# setting_keys and app_config checks (CFG-6, CFG-5 pinned again at source level).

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

BP=lib/utils/background_push.dart
SK=lib/config/setting_keys.dart
AC=lib/config/app_config.dart

# CFG-3: pusher registration shape and format source
check_has "CFG-3 .data_message suffix" "$BP" "'.data_message'"
check_has "CFG-3 data_message key" "$BP" "'data_message':"
check_has "CFG-3 pusher format from setting" "$BP" "AppSettings.pushNotificationsPusherFormat.value"

# CFG-4: Firebase push switched on
check_has "CFG-4 FcmSharedIsolate imported" "$BP" "import 'package:fcm_shared_isolate/fcm_shared_isolate.dart';"
check_has "CFG-4 firebaseEnabled = true" "$BP" "firebaseEnabled = true;"
if [ ! -f "$BP" ]; then fail "CFG-4 no GOOGLE_SERVICES markers" "missing file $BP"
elif tr -d '\r' < "$BP" | grep -qF "<GOOGLE_SERVICES>"; then
  fail "CFG-4 no GOOGLE_SERVICES markers" "marker found in $BP"
else ok "CFG-4 no GOOGLE_SERVICES markers"; fi

# setting_keys: native OIDC off
if [ -f "$SK" ] && code "$SK" | grep -E "enableMatrixNativeOIDC<bool>\(.*, *false\)" >/dev/null; then
  ok "enableMatrixNativeOIDC default false"
else fail "enableMatrixNativeOIDC default false" "enableMatrixNativeOIDC<bool>(..., false) not found in $SK"; fi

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

# app_config: no encryption
check_has "canEncrypt = false" "$AC" "canEncrypt = false"

exit $FAILED
