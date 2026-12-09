// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Test harness: mounts the fork's `Matrix` widget so code under test can call
// `Matrix.of(context)`.

import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
// The package comes in through the fluffychat dependency.
// ignore: depend_on_referenced_packages
import 'package:matrix/matrix.dart';

import 'fake_client.dart';

const _childKey = ValueKey('pump_matrix_child');

/// The fork's translations are deferred libraries: a `MaterialApp` that uses
/// `L10n.localizationsDelegates` builds nothing until a timer has run. Call
/// this once after `pumpWidget`.
Future<void> pumpL10n(WidgetTester tester) =>
    tester.pump(const Duration(milliseconds: 100));

/// Lets requests to the fake server finish while a widget waits for them.
///
/// The Matrix client sends its requests outside the fake clock of
/// `testWidgets`, so `tester.pump` alone never completes one. Each round gives
/// the real event loop a moment, then advances the fake clock by 100 ms.
Future<void> pumpWithRequests(WidgetTester tester, {int rounds = 6}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Runs [pumpWithRequests] one round at a time until [done] holds, for work
/// that takes many trips to the real event loop. Hive is the usual reason:
/// opening the METAL member box is a chain of file operations, and each one
/// needs a round of its own, so the six rounds of [pumpWithRequests] end
/// before `MetalApi` has even sent its request.
///
/// Fails the test when [done] still does not hold after [maxRounds].
Future<void> pumpUntil(
  WidgetTester tester,
  bool Function() done, {
  int maxRounds = 150,
}) async {
  for (var i = 0; i < maxRounds && !done(); i++) {
    await pumpWithRequests(tester, rounds: 1);
  }
  expect(done(), isTrue, reason: 'still waiting after $maxRounds rounds');
}

/// Takes the widget tree down and lets the timers it left behind run out.
///
/// The chat list, the chat page and the navigation rail limit their rebuilds
/// with the fork's `rateLimit(1 s)` streams, which leave a one-second timer.
/// A test must do this before it ends, or it fails with "a Timer is still
/// pending". [testWidgetsThenUnmount] does it for a whole test.
Future<void> unmountAndRunOutTimers(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 2));
}

/// Runs [body], then [cleanUp] whether [body] passed or failed: `try/finally`
/// for clean-up that must happen inside the test body, where an error from
/// the clean-up must not hide the failure of the test.
///
/// When [body] fails, its failure is the one reported and an error from
/// [cleanUp] is dropped. When [body] passes, an error from [cleanUp] fails
/// the test.
Future<void> runThenCleanUp(
  Future<void> Function() body,
  Future<void> Function() cleanUp,
) async {
  (Object, StackTrace)? failure;
  try {
    await body();
  } catch (error, stack) {
    failure = (error, stack);
  }
  try {
    await cleanUp();
  } catch (_) {
    if (failure == null) rethrow;
  }
  if (failure != null) Error.throwWithStackTrace(failure.$1, failure.$2);
}

/// `testWidgets`, followed by [unmountAndRunOutTimers] whether [body] passed
/// or failed (`addTearDown` would run too late for the timer check, and
/// without the clean-up one failing test makes the next one fail too).
/// A failure of [body] is never hidden by the clean-up; see [runThenCleanUp].
void testWidgetsThenUnmount(
  String description,
  Future<void> Function(WidgetTester tester) body,
) => testWidgets(
  description,
  (tester) =>
      runThenCleanUp(() => body(tester), () => unmountAndRunOutTimers(tester)),
);

/// Creates the fake logged-in client outside the fake clock of `testWidgets`
/// and disposes it when the test ends.
///
/// [holdFirstSync] and [claimEncryption] are passed on to
/// [fakeLoggedInClient].
Future<Client> pumpLoggedInClient(
  WidgetTester tester, {
  bool holdFirstSync = false,
  bool claimEncryption = false,
}) async {
  final client = (await tester.runAsync(
    () => fakeLoggedInClient(
      holdFirstSync: holdFirstSync,
      claimEncryption: claimEncryption,
    ),
  ))!;
  addTearDown(() => client.dispose(closeDatabase: true));
  return client;
}

/// Pumps `MaterialApp > Matrix > child` and returns the child's context.
///
/// Without [child], a `SizedBox` is pumped: enough for code that only needs a
/// context below `Matrix`. [child] is wrapped in a `KeyedSubtree`; the
/// returned context is that subtree's.
///
/// [clients] is the list `Matrix` holds, by reference: add a client from
/// `fakeLoggedInClient()` to it later to go from logged out to logged in.
/// An empty list (or only logged-out clients) is the logged-out state.
Future<BuildContext> pumpMatrix(
  WidgetTester tester,
  List<Client> clients, {
  Widget? child,
}) async {
  final store = await initFakeAppSettings();
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: L10n.localizationsDelegates,
      supportedLocales: L10n.supportedLocales,
      home: Matrix(
        clients: clients,
        store: store,
        child: KeyedSubtree(key: _childKey, child: child ?? const SizedBox()),
      ),
    ),
  );
  await pumpL10n(tester);
  return tester.element(find.byKey(_childKey));
}

/// Makes the test window a phone in portrait (400×800 logical pixels), below
/// the width at which the fork switches to its two-column layout. The size is
/// reset when the test ends.
void usePhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Pumps `MaterialApp.router > Matrix > home`, for widgets that navigate with
/// GoRouter, and returns the router.
///
/// [home] is the page at `/`. [routes] are the places the test expects the
/// widget to go; read where it went with [routerLocation]. `Matrix` sits above the
/// navigator, as in the app, so pages and dialogs both find it.
Future<GoRouter> pumpMatrixRouter(
  WidgetTester tester,
  List<Client> clients, {
  required Widget home,
  List<RouteBase> routes = const [],
}) async {
  final store = await initFakeAppSettings();
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => home),
      ...routes,
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router,
      localizationsDelegates: L10n.localizationsDelegates,
      supportedLocales: L10n.supportedLocales,
      builder: (context, child) =>
          Matrix(clients: clients, store: store, child: child),
    ),
  );
  await pumpL10n(tester);
  return router;
}

/// A route that only shows where the router went: `opened <uri>`.
GoRoute landingRoute(String path) => GoRoute(
  path: path,
  builder: (context, state) => Scaffold(body: Text('opened ${state.uri}')),
);

/// Where [router] is now.
Uri routerLocation(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri;
