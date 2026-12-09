// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/config/setting_keys.dart'; // METAL: show_no_google
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'flows/auth_flows.dart';
import 'flows/basic_messaging.dart';
import 'flows/chat_flows.dart';
import 'flows/login_and_chat_backup.dart';
import 'flows/metal_flows.dart'; // METAL: L3 flows
import 'flows/multi_account.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // METAL: the CI emulator has no Google Play services, so FCM fails and the
  // "Push notifications not available" dialog's barrier blocks later taps.
  // AppSettings.init() hands back the same SharedPreferences singleton that
  // app.main and BackgroundPush._noFcmWarning read, so this holds for every
  // test and every app restart.
  setUp(() async {
    await AppSettings.init();
    await AppSettings.showNoGoogle.setItem(true);
    // Not expect(): it is a guarded test API and conflicts with a pump left
    // pending by a failed earlier test, failing every later test.
    if (!AppSettings.showNoGoogle.value) {
      throw StateError('AppSettings.showNoGoogle did not read back true');
    }
  });

  group('FluffyChat Integration Tests', () {
    testWidgets('Login and logout flow', loginAndChatBackup);
    testWidgets('Basic Messaging', basicMessaging);
    // METAL: AppConfig.canAddAccounts is false, which hides "Add account",
    // so the upstream multi-account flow cannot run in this fork.
    if (AppConfig.canAddAccounts) testWidgets('Multi-Account', multiAccount);
    testWidgets('Archive chats', archiveChats);
    // METAL: flows against the local Synapse (test map CHAT-15 .. CHAT-18).
    testWidgets('METAL: start a DM and send text', metalDirectMessage);
    testWidgets('METAL: create a group, invite, accept', metalGroupInvite);
    testWidgets('METAL: send an image in a group', metalGroupImage);
    testWidgets('METAL: react to a message', metalReaction);
    // METAL: Gary's 2.11.6 features (test map CHAT-19 .. CHAT-21).
    testWidgets('METAL: invite from the invite screen', metalInviteScreen);
    testWidgets('METAL: sticker tab of the reaction picker', metalStickerTab);
    testWidgets('METAL: rotate an image in the editor', metalImageEditor);
    testWidgets('Final logout', finalLogout);
  });
}
