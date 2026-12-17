// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Characterization test for METAL's chat settings page (CFG-8 in
// docs/testing/metal-test-map.md in the app repo).

import 'package:fluffychat/config/setting_keys.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/pages/settings_chat/settings_chat.dart';
import 'package:fluffychat/utils/platform_infos.dart';
import 'package:fluffychat/widgets/settings_switch_list_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Finder switchFor(AppSettings<bool> setting) => find.byWidgetPredicate(
  (widget) => widget is SettingsSwitchListTile && widget.setting == setting,
);

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await AppSettings.init();
  });

  Future<L10n> pumpSettingsChat(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        home: SettingsChat(),
      ),
    );
    await tester.pumpAndSettle();
    return L10n.of(tester.element(find.byType(SettingsChat)));
  }

  testWidgets('the page builds with its other switches', (tester) async {
    await pumpSettingsChat(tester);

    // Guards the two "absent" checks below against an empty page.
    expect(switchFor(AppSettings.renderHtml), findsOneWidget);
    expect(switchFor(AppSettings.hideUnknownEvents), findsOneWidget);
  });

  testWidgets('CFG-8 no "hide redacted messages" switch', (tester) async {
    final l10n = await pumpSettingsChat(tester);

    expect(switchFor(AppSettings.hideRedactedEvents), findsNothing);
    expect(find.text(l10n.hideRedactedMessages), findsNothing);
  });

  testWidgets('CFG-8 "Spell check" switch is shown on mobile only', (
    tester,
  ) async {
    await pumpSettingsChat(tester);

    // PlatformInfos.isMobile reads dart:io, which a test cannot override, so
    // this checks the branch for the machine the test runs on: hidden on a
    // desktop host or CI runner, shown when run on an Android or iOS device.
    final expected = PlatformInfos.isMobile ? findsOneWidget : findsNothing;
    expect(switchFor(AppSettings.spellCheck), expected);
    expect(find.text('Spell check'), expected);
  });
}
