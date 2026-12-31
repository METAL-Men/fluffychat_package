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
import 'flows/chat_details.dart';
import 'flows/chat_flows.dart';
import 'flows/chat_list_actions.dart';
import 'flows/direct_chat.dart';
import 'flows/login_and_chat_backup.dart';
import 'flows/message_actions.dart';
import 'flows/metal_flows.dart'; // METAL: L3 flows
import 'flows/multi_account.dart';
import 'flows/settings_flows.dart';
import 'flows/spaces.dart';
import 'utils/app_matrix.dart'; // METAL: disposeAppClients

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // METAL: the integration binding has no test timeout, so one stuck test
  // held the CI job until its 60-minute limit and no later test reported
  // (fork PR #3, 2026-12-10). A passing test takes under a minute.
  binding.defaultTestTimeout = const Timeout(Duration(minutes: 3));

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
    testWidgets(
      'Login and logout flow',
      _thenDisposeClients(loginAndChatBackup),
    );
    testWidgets('Basic Messaging', _thenDisposeClients(basicMessaging));
    testWidgets('Message actions', _thenDisposeClients(messageActions));
    testWidgets('Chat list actions', _thenDisposeClients(chatListActions));
    testWidgets('Chat details', _thenDisposeClients(chatDetails));
    // METAL: this flow expects redacted messages to show until it hides them;
    // METAL hides them by default.
    if (!AppSettings.hideRedactedEvents.defaultValue) {
      testWidgets('Settings', _thenDisposeClients(settings));
    }
    // METAL: members cannot create spaces.
    if (AppConfig.canCreateNewSpace) {
      testWidgets('Spaces', _thenDisposeClients(spaces));
    }
    // METAL: AppConfig.canAddAccounts is false, which hides "Add account",
    // so the upstream flows with two accounts cannot run in this fork.
    if (AppConfig.canAddAccounts) {
      testWidgets('Multi-Account', _thenDisposeClients(multiAccount));
      testWidgets('Direct chat', _thenDisposeClients(directChat));
    }
    testWidgets('Archive chats', _thenDisposeClients(archiveChats));
    // METAL: flows against the local Synapse (test map CHAT-15 .. CHAT-18).
    testWidgets(
      'METAL: start a DM and send text',
      _thenDisposeClients(metalDirectMessage),
    );
    testWidgets(
      'METAL: create a group, invite, accept',
      _thenDisposeClients(metalGroupInvite),
    );
    testWidgets(
      'METAL: send an image in a group',
      _thenDisposeClients(metalGroupImage),
    );
    testWidgets(
      'METAL: react to a message',
      _thenDisposeClients(metalReaction),
    );
    // METAL: Gary's 2.11.6 features (test map CHAT-19 .. CHAT-21).
    testWidgets(
      'METAL: invite from the invite screen',
      _thenDisposeClients(metalInviteScreen),
    );
    testWidgets(
      'METAL: sticker tab of the reaction picker',
      _thenDisposeClients(metalStickerTab),
    );
    testWidgets(
      'METAL: rotate an image in the editor',
      _thenDisposeClients(metalImageEditor),
    );
    testWidgets('Final logout', _thenDisposeClients(finalLogout));
  });
}

/// METAL: runs [flow], then stops the app's Matrix clients before the test
/// framework unmounts the app. Each test starts the app again from the
/// stored session; see `disposeAppClients` for why the old clients must not
/// keep syncing.
Future<void> Function(WidgetTester) _thenDisposeClients(
  Future<void> Function(WidgetTester) flow,
) => (tester) async {
  try {
    await flow(tester);
  } finally {
    await disposeAppClients();
  }
};
