// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Characterization tests for the message input bar
// (lib/pages/chat/input_bar.dart). Row ids refer to
// docs/testing/metal-test-map.md.
//
// CHAT-8 also says autocorrect is off on web whatever the setting. That half
// (`!kIsWeb`) cannot be reached from a VM test.

// These packages come in through the fluffychat dependency.
// ignore_for_file: depend_on_referenced_packages

import 'package:fluffychat/config/setting_keys.dart';
import 'package:fluffychat/pages/chat/input_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

import '../helpers/fake_client.dart';
import '../helpers/pump_matrix.dart';

Future<TextField> _pumpInputBar(WidgetTester tester, Client client) async {
  await pumpMatrix(
    tester,
    [client],
    child: Scaffold(
      body: InputBar(
        room: client.getRoomById(RoomId(fakeRoomId))!,
        minLines: 1,
        maxLines: 8,
        autofocus: false,
        keyboardType: TextInputType.multiline,
        onSubmitted: (_) {},
        onChanged: (_) {},
        controller: TextEditingController(),
        focusNode: FocusNode(),
        decoration: const InputDecoration(),
        suggestionEmojis: const [],
      ),
    ),
  );
  return tester.widget<TextField>(find.byType(TextField));
}

void main() {
  testWidgets('CHAT-8 spell check is off by default, so autocorrect is off', (
    tester,
  ) async {
    final client = await pumpLoggedInClient(tester);

    final field = await _pumpInputBar(tester, client);

    expect(AppSettings.spellCheck.value, isFalse);
    expect(field.autocorrect, isFalse);
  });

  testWidgets('CHAT-8 autocorrect follows the spell-check setting', (
    tester,
  ) async {
    final client = await pumpLoggedInClient(tester);
    addTearDown(() => AppSettings.store.remove(AppSettings.spellCheck.key));
    await AppSettings.spellCheck.setItem(true);

    final field = await _pumpInputBar(tester, client);

    expect(field.autocorrect, isTrue);
  });

  testWidgets('CHAT-8 keyboard suggestions and IME learning stay on, with '
      'spell check off or on', (tester) async {
    final client = await pumpLoggedInClient(tester);
    addTearDown(() => AppSettings.store.remove(AppSettings.spellCheck.key));

    var field = await _pumpInputBar(tester, client);
    expect(field.enableSuggestions, isTrue);
    expect(field.enableIMEPersonalizedLearning, isTrue);

    await AppSettings.spellCheck.setItem(true);
    await tester.pumpWidget(const SizedBox());
    field = await _pumpInputBar(tester, client);
    expect(field.enableSuggestions, isTrue);
    expect(field.enableIMEPersonalizedLearning, isTrue);
  });

  testWidgets('CHAT-8 the bar sets no spell-check configuration of its own', (
    tester,
  ) async {
    final client = await pumpLoggedInClient(tester);

    final field = await _pumpInputBar(tester, client);

    expect(field.spellCheckConfiguration, isNull);
    expect(field.textCapitalization, TextCapitalization.sentences);
  });
}
