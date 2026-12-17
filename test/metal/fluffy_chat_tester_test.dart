// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// CI saves no screenshots, so when an integration wait times out the
// tester prints what is on screen. These tests pin what that line contains.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../integration_test/utils/fluffy_chat_tester.dart';

void main() {
  // flutter_test fails a test that leaves debugPrint changed, so restore it
  // before the test body ends.
  List<String> dumpOf(WidgetTester tester) {
    final printed = <String>[];
    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) => printed.add(message ?? '');
    try {
      FluffyChatTester(tester).dumpScreen();
    } finally {
      debugPrint = original;
    }
    return printed;
  }

  testWidgets('dumpScreen lists on-screen texts, dialogs and SnackBars', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(title: const Text('Invite contact')),
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Contact has been invited to the group'),
                ),
              ),
              child: const Text('Invite'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Invite'));
    await tester.pumpAndSettle();

    final printed = dumpOf(tester);

    expect(printed, hasLength(1));
    expect(printed.single, startsWith('[INTEGRATION TEST] SCREEN: '));
    expect(printed.single, contains('0 dialog(s), 1 SnackBar(s)'));
    expect(printed.single, contains('Invite contact'));
    expect(printed.single, contains('Contact has been invited to the group'));
  });

  testWidgets('dumpScreen leaves out pages below an opaque route', (
    tester,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        home: const Scaffold(body: Text('Chat list below')),
      ),
    );
    navigator.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('Page on top')),
      ),
    );
    await tester.pumpAndSettle();

    final printed = dumpOf(tester);

    expect(printed.single, contains('Page on top'));
    expect(printed.single, isNot(contains('Chat list below')));
  });
}
