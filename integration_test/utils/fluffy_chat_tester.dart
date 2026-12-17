// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/main.dart' as app;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Dialog, SnackBar; // METAL

extension type FluffyChatTester(WidgetTester tester) {
  static int _printCounter = 1;

  void _print(String message) {
    debugPrint(
      '[INTEGRATION TEST] ${DateTime.now().toIso8601String()} | Step ${_printCounter++} -  $message',
    );
  }

  /// METAL: prints what is on screen, for a failed wait. CI saves no
  /// screenshots, so this is the only record of where a flow got stuck.
  /// Lists the open routes' dialogs and SnackBars and every on-screen text;
  /// offstage widgets (routes below an opaque page) are left out.
  void dumpScreen() {
    final texts = find
        .byWidgetPredicate((w) => w is Text || w is RichText)
        .evaluate()
        .map(
          (e) => switch (e.widget) {
            final Text t => t.data ?? t.textSpan?.toPlainText() ?? '',
            final RichText r => r.text.toPlainText(),
            _ => '',
          },
        )
        .map((s) => s.trim().replaceAll('\n', ' '))
        .where((s) => s.isNotEmpty)
        .toSet();
    debugPrint(
      '[INTEGRATION TEST] SCREEN: '
      '${find.byType(Dialog).evaluate().length} dialog(s), '
      '${find.byType(SnackBar).evaluate().length} SnackBar(s), '
      '${texts.length} text(s): ${texts.join(' | ')}',
    );
  }

  Future<bool> isVisible(
    Object object, {
    Duration timeout = const Duration(seconds: 3),
  }) async {
    final end = DateTime.now().add(timeout);
    while (object.toFinder().evaluate().isEmpty) {
      if (DateTime.now().isAfter(end)) {
        return false;
      }
      await tester.pump(const Duration(milliseconds: 500));
    }
    return true;
  }

  Future<void> waitFor(
    Object object, {
    Duration timeout = const Duration(seconds: 30),
  }) async {
    _print('👀 Waiting for "$object" (${timeout.inSeconds}s)');
    final end = DateTime.now().add(timeout);
    while (object.toFinder().evaluate().isEmpty) {
      if (DateTime.now().isAfter(end)) {
        dumpScreen(); // METAL
        throw Exception('⏱️ Timed out waiting for "$object"!');
      }
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  /// METAL: a tap whose center is covered (a SnackBar, a page or list still
  /// settling) is lost with only a warning, and the flow fails later. Wait up
  /// to [timeout] until [finder] is hit-testable; then tap anyway, as before.
  Future<void> _waitUntilHitTestable(
    Finder finder, {
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final end = DateTime.now().add(timeout);
    while (finder.hitTestable().evaluate().isEmpty) {
      if (DateTime.now().isAfter(end)) {
        _print('⚠️ "$finder" is still not hit-testable; tapping anyway');
        return;
      }
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<Finder> _ensureVisible(Object object, {int? index}) async {
    var finder = object.toFinder();
    if (finder.evaluate().isEmpty) await waitFor(object);

    if (finder.evaluate().length > 1) {
      if (index == null) {
        throw Exception(
          '⚠️ Found ${finder.evaluate().length} "$object" objects. Please specify an index!',
        );
      }
      if (finder.evaluate().length <= index) {
        throw Exception(
          '⚠️ Found ${finder.evaluate().length} "$object" objects. So index $index does not exist!',
        );
      }
      finder = finder.at(index);
    }
    return finder;
  }

  Future<void> tapOn(
    Object object, {
    int? index,
    bool pumpAndSettle = true,
  }) async {
    final finder = await _ensureVisible(object, index: index);
    await _waitUntilHitTestable(finder); // METAL

    _print('👆 Tapping on "$object"');
    await tester.tap(finder);
    if (pumpAndSettle) await tester.pumpAndSettle();
  }

  Future<void> goBack() => tapOn(find.byTooltip('Back'));

  Future<void> enterText(
    Object object,
    String text, {
    int? index,
    bool pumpAndSettle = true,
  }) async {
    final finder = await _ensureVisible(object, index: index);

    _print('⌨️ Enter "$text" into "$object"');
    await tester.enterText(finder, text);
    FocusManager.instance.primaryFocus?.unfocus();
    if (pumpAndSettle) await tester.pumpAndSettle();
  }

  Future<void> scrollUntilVisible(
    Object object, {
    int? index,
    Object? scrollable,
  }) async {
    _print('📜 Scrolling to "$object"');
    await tester.scrollUntilVisible(
      object.toFinder(),
      500.0,
      scrollable: scrollable?.toFinder() ?? find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
  }
}

extension on Object {
  Finder toFinder() => switch (this) {
    final Finder finder => finder,
    final String string => find.text(string),
    final Key key => find.byKey(key),
    final IconData icon => find.byIcon(icon),
    final Type type => find.byType(type),
    final Widget widget => find.byWidget(widget),
    _ => throw Exception('Unsupported finder type: $runtimeType'),
  };
}

extension StartTest on WidgetTester {
  Future<FluffyChatTester> startFluffyChatTest() async {
    app.main(['integration_test']);

    return FluffyChatTester(this);
  }
}
