// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/pages/chat_list/chat_list.dart';
import 'package:fluffychat/widgets/chat_settings_popup_menu.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/fluffy_chat_tester.dart';
import 'auth_flows.dart';

Future<void> archiveChats(WidgetTester widgetTester) =>
    widgetTester.startFluffyChatTest().then((tester) => tester._archiveChats());

extension ChatFlows on FluffyChatTester {
  static const String groupChatName = 'Test Group 01';

  Future<void> ensureGroupChatCreated() async {
    if (await isVisible(groupChatName)) return;
    await tapOn(FloatingActionButton);
    await tapOn('Create group');
    await enterText(TextField, groupChatName, index: 0);
    await tapOn('Create');
    await waitFor(Key('chat_input_field'));
    await goBack();
  }

  Future<void> sendMessage(String text, {bool confirmTrust = false}) async {
    await enterText(Key('chat_input_field'), text);
    // METAL: probably the emulator's keyboard putting the previous text back while
    // a message is edited: CI once sent the old text. Enter it again if so.
    final input = find.descendant(
      of: find.byKey(Key('chat_input_field')),
      matching: find.byType(EditableText),
    );
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 500));
      if (tester.widget<EditableText>(input).controller.text == text) break;
      await enterText(Key('chat_input_field'), text);
    }
    await tapOn(Key('send_button'));
    // Trust the crypto identity of a new contact:
    if (confirmTrust) await tapOn('Continue');
    await waitUntilGone(Key('send_button'));
    await waitFor(text);
  }

  Future<void> _archiveChats() async {
    await ensureLoggedIn();
    await ensureGroupChatCreated();
    await tapOn(groupChatName);
    await tapOn(ChatSettingsPopupMenu);
    await tapOn('Leave');
    await waitFor('Are you sure?');
    await tapOn('Leave');
    await waitFor(ChatList);

    // METAL: the menu has no archive entry, so upstream's steps that open and
    // clear the archive are left out. Check that it stays that way.
    await tapOn(Key('accounts_and_settings_buttons'));
    await waitFor('Settings');
    expect(find.text('Archive'), findsNothing);
  }
}
