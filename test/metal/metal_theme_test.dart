// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Characterization tests for METAL's fixed look: the colour scheme built by
// FluffyThemes and the always-dark MaterialApp. Row ids (CFG-n) refer to
// docs/testing/metal-test-map.md in the app repo.

import 'package:fluffychat/config/themes.dart';
import 'package:fluffychat/widgets/fluffy_chat_app.dart';
import 'package:fluffychat/widgets/theme_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<BuildContext> pumpContext(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  return tester.element(find.byType(SizedBox));
}

void main() {
  group('CFG-12 fixed colour scheme', () {
    // Literals recorded from v1.9.0-rc1.
    testWidgets('dark theme', (tester) async {
      final context = await pumpContext(tester);
      final scheme = FluffyThemes.buildTheme(
        context,
        Brightness.dark,
      ).colorScheme;

      expect(scheme.primary, const Color(0xFFC61130));
      expect(scheme.secondary, const Color(0xFFC8C6C7));
      expect(scheme.surface, const Color(0xFF1E1E1E));
    });

    testWidgets('light theme', (tester) async {
      final context = await pumpContext(tester);
      final scheme = FluffyThemes.buildTheme(
        context,
        Brightness.light,
      ).colorScheme;

      expect(scheme.primary, const Color(0xFFC61130));
      expect(scheme.secondary, const Color(0xFF5F5E5F));
      expect(scheme.surface, const Color(0xFF1E1E1E));
    });

    testWidgets('a seed colour does not change the scheme', (tester) async {
      final context = await pumpContext(tester);
      final scheme = FluffyThemes.buildTheme(
        context,
        Brightness.dark,
        Colors.green,
      ).colorScheme;

      expect(scheme.primary, const Color(0xFFC61130));
      expect(scheme.secondary, const Color(0xFFC8C6C7));
      expect(scheme.surface, const Color(0xFF1E1E1E));
    });
  });

  group('FluffyChatApp MaterialApp', () {
    // Builds the MaterialApp that FluffyChatApp hands to Flutter without
    // mounting it, so no Matrix client or plugin is needed.
    Future<MaterialApp> buildMaterialApp(
      WidgetTester tester,
      ThemeMode themeMode,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final store = await SharedPreferences.getInstance();
      final context = await pumpContext(tester);
      final app = FluffyChatApp(
        clients: const [],
        store: store,
        appLockSettings: (pincode: null, useBiometrics: false),
      );
      final themeBuilder = app.build(context) as ThemeBuilder;
      return themeBuilder.builder(context, themeMode, null) as MaterialApp;
    }

    testWidgets('CFG-13 light and dark theme are both dark', (tester) async {
      for (final themeMode in ThemeMode.values) {
        final materialApp = await buildMaterialApp(tester, themeMode);

        expect(materialApp.theme!.brightness, Brightness.dark);
        expect(materialApp.darkTheme!.brightness, Brightness.dark);
        expect(materialApp.theme!.colorScheme.brightness, Brightness.dark);
        expect(materialApp.darkTheme!.colorScheme.brightness, Brightness.dark);
      }
    });

    testWidgets('CFG-19 app title is METAL Connect', (tester) async {
      final materialApp = await buildMaterialApp(tester, ThemeMode.system);

      expect(materialApp.title, 'METAL Connect');
    });
  });
}
