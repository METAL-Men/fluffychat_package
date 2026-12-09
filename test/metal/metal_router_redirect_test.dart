// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Characterization test for the fork router's top-level redirect, the
// cold-start path for METAL app links (CFG-21 in
// docs/testing/metal-test-map.md in the app repo).

import 'package:fluffychat/widgets/fluffy_chat_app.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  Future<String?> topRedirect(WidgetTester tester, String location) async {
    await tester.pumpWidget(const SizedBox());
    final context = tester.element(find.byType(SizedBox));
    final configuration = FluffyChatApp.router.configuration;
    return configuration.topRedirect(
      context,
      GoRouterState(
        configuration,
        uri: Uri.parse(location),
        matchedLocation: '',
        fullPath: '',
        pathParameters: const {},
        pageKey: const ValueKey('metal-router-redirect-test'),
      ),
    );
  }

  testWidgets('CFG-21 a men.metal://chat/ link goes to the new-chat page with '
      'the link as fragment', (tester) async {
    expect(
      await topRedirect(tester, 'men.metal://chat/@bob:metal.men'),
      '/rooms/newprivatechat#men.metal://chat/@bob:metal.men',
    );
    expect(
      await topRedirect(tester, 'men.metal://chat/!room:metal.men'),
      '/rooms/newprivatechat#men.metal://chat/!room:metal.men',
    );
  });

  testWidgets('CFG-21 other locations are not redirected', (tester) async {
    expect(await topRedirect(tester, '/rooms'), isNull);
    expect(await topRedirect(tester, '/rooms/!room:metal.men'), isNull);
    // A different scheme or host is not a METAL chat link.
    expect(await topRedirect(tester, 'men.metal://login'), isNull);
    expect(await topRedirect(tester, 'im.fluffychat://chat/@bob:x'), isNull);
  });
}
