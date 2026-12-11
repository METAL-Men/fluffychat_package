// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Characterization tests for the forward/share dialog
// (lib/widgets/share_scaffold_dialog.dart). Row ids refer to
// docs/testing/metal-test-map.md.
//
// The chat list hands the dialog its clients, its store and its own context
// (`outerContext`); that it does is tested in chat_list_share_in_test.dart.
//
// CHAT-20 says the dialog builds without a `Matrix` ancestor when it is given
// clients and a store. Today it does not: see the "no Matrix above" group.

import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:fluffychat/widgets/share_scaffold_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_client.dart';
import '../helpers/fake_rooms.dart';
import '../helpers/pump_matrix.dart';

const _roomId = '!forge:metal.men';

/// What the router was asked to open, and the `extra` it was given.
class _Opened {
  String? location;
  Object? extra;
}

/// A page with an "open" button that shows the dialog the way the chat list
/// does: clients, store and the page's own context handed in.
Widget _opener(
  List<ShareItem> items, {
  List<Client>? clients,
  SharedPreferences? store,
}) => Builder(
  builder: (context) => Scaffold(
    body: TextButton(
      onPressed: () => showDialog<void>(
        context: context,
        useSafeArea: false,
        builder: (_) => ShareScaffoldDialog(
          items: items,
          clients: clients,
          store: store,
          outerContext: context,
        ),
      ),
      child: const Text('open'),
    ),
  ),
);

GoRoute _roomRoute(_Opened opened) => GoRoute(
  path: '/rooms/:roomid',
  builder: (context, state) {
    opened.location = state.uri.toString();
    opened.extra = state.extra;
    return Scaffold(body: Text('room ${state.pathParameters['roomid']}'));
  },
);

void main() {
  group('CHAT-20 with Matrix above, as in the app', () {
    testWidgets('lists the rooms the member can post in', (tester) async {
      usePhoneScreen(tester);
      final client = await pumpLoggedInClient(tester);
      await syncJoinedRoom(tester, client, _roomId, name: 'Forge Group');
      await syncInvitedRoom(
        tester,
        client,
        '!invited:metal.men',
        name: 'Invited Group',
      );
      final store = await initFakeAppSettings();
      await pumpMatrixRouter(
        tester,
        [client],
        home: _opener(
          [TextShareItem('Hello')],
          clients: [client],
          store: store,
        ),
      );

      await tester.tap(find.text('open'));
      await pumpWithRequests(tester);
      final l10n = L10n.of(tester.element(find.byType(ShareScaffoldDialog)));

      expect(find.text(l10n.share), findsOneWidget);
      expect(find.text('Forge Group'), findsOneWidget);
      expect(find.text('Invited Group'), findsNothing);
      expect(find.text('Error'), findsNothing);
      // Nothing chosen yet, so no Forward button.
      expect(find.byType(ElevatedButton), findsNothing);
    });

    testWidgets('choosing a room and confirming goes to that room with the '
        'items', (tester) async {
      usePhoneScreen(tester);
      final client = await pumpLoggedInClient(tester);
      await syncJoinedRoom(tester, client, _roomId, name: 'Forge Group');
      final store = await initFakeAppSettings();
      final items = <ShareItem>[
        TextShareItem('Hello'),
        ContentShareItem({'msgtype': 'm.text', 'body': 'Forwarded'}),
      ];
      final opened = _Opened();
      final router = await pumpMatrixRouter(
        tester,
        [client],
        home: _opener(items, clients: [client], store: store),
        routes: [_roomRoute(opened)],
      );

      await tester.tap(find.text('open'));
      await pumpWithRequests(tester);
      final l10n = L10n.of(tester.element(find.byType(ShareScaffoldDialog)));

      await tester.tap(find.text('Forge Group'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, l10n.forward));
      await tester.pumpAndSettle();

      // Text and message items need a confirmation first.
      expect(find.text(l10n.forwardCountMessages(2)), findsOneWidget);
      expect(opened.location, isNull);
      await tester.tap(find.text(l10n.forward).last);
      await tester.pumpAndSettle();

      expect(routerLocation(router).toString(), '/rooms/$_roomId');
      expect(opened.location, '/rooms/$_roomId');
      expect(opened.extra, same(items));
      expect(find.byType(ShareScaffoldDialog), findsNothing);
      expect(find.text('room $_roomId'), findsOneWidget);
    });

    testWidgets('cancelling the confirmation stays in the dialog', (
      tester,
    ) async {
      usePhoneScreen(tester);
      final client = await pumpLoggedInClient(tester);
      await syncJoinedRoom(tester, client, _roomId, name: 'Forge Group');
      final store = await initFakeAppSettings();
      final opened = _Opened();
      await pumpMatrixRouter(
        tester,
        [client],
        home: _opener(
          [TextShareItem('Hello')],
          clients: [client],
          store: store,
        ),
        routes: [_roomRoute(opened)],
      );

      await tester.tap(find.text('open'));
      await pumpWithRequests(tester);
      final l10n = L10n.of(tester.element(find.byType(ShareScaffoldDialog)));
      await tester.tap(find.text('Forge Group'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, l10n.forward));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.cancel));
      await tester.pumpAndSettle();

      expect(opened.location, isNull);
      expect(find.byType(ShareScaffoldDialog), findsOneWidget);
    });
  });

  group('CHAT-20 with no router above the dialog', () {
    testWidgets('choosing a room goes to it through outerContext', (
      tester,
    ) async {
      usePhoneScreen(tester);
      final client = await pumpLoggedInClient(tester);
      await syncJoinedRoom(tester, client, _roomId, name: 'Forge Group');
      final store = await initFakeAppSettings();
      final items = <ShareItem>[TextShareItem('Hello')];
      final opened = _Opened();

      // Two apps side by side. The upper one has the GoRouter; its page's
      // context is the dialog's outerContext. The dialog opens in the lower
      // one, which has Matrix but no GoRouter.
      late BuildContext routerPageContext;
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) {
              routerPageContext = context;
              return const Scaffold(body: Text('router page'));
            },
          ),
          _roomRoute(opened),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              Expanded(
                child: MaterialApp.router(
                  routerConfig: router,
                  localizationsDelegates: L10n.localizationsDelegates,
                  supportedLocales: L10n.supportedLocales,
                ),
              ),
              Expanded(
                child: MaterialApp(
                  localizationsDelegates: L10n.localizationsDelegates,
                  supportedLocales: L10n.supportedLocales,
                  builder: (context, child) =>
                      Matrix(clients: [client], store: store, child: child),
                  home: Builder(
                    builder: (context) => Scaffold(
                      body: TextButton(
                        onPressed: () => showDialog<void>(
                          context: context,
                          useSafeArea: false,
                          builder: (_) => ShareScaffoldDialog(
                            items: items,
                            clients: [client],
                            store: store,
                            outerContext: routerPageContext,
                          ),
                        ),
                        child: const Text('open'),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      await pumpL10n(tester);

      await tester.tap(find.text('open'));
      await pumpWithRequests(tester);
      final l10n = L10n.of(tester.element(find.byType(ShareScaffoldDialog)));
      await tester.tap(find.text('Forge Group'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, l10n.forward));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.forward).last);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(ShareScaffoldDialog), findsNothing);
      expect(routerLocation(router).toString(), '/rooms/$_roomId');
      expect(opened.location, '/rooms/$_roomId');
      expect(opened.extra, same(items));
    });
  });

  group('CHAT-20 with no Matrix above', () {
    /// Pumps the opener page in an app that has a router but no `Matrix`.
    Future<void> pumpWithoutMatrix(WidgetTester tester, Widget home) async {
      usePhoneScreen(tester);
      final router = GoRouter(
        routes: [GoRoute(path: '/', builder: (context, state) => home)],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
        ),
      );
      await pumpL10n(tester);
    }

    testWidgets('and no clients or store, it says so instead of crashing', (
      tester,
    ) async {
      await pumpWithoutMatrix(tester, _opener([TextShareItem('Hello')]));

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('Error'), findsOneWidget);
      expect(
        find.text(
          'Matrix context not found. '
          'Please provide clients and store parameters.',
        ),
        findsOneWidget,
      );
    });

    // Known defect, pinned as it is today. The dialog does mount its own
    // `Matrix` from the clients and store, but then builds its content with
    // the context above that `Matrix`, so the lookup fails again. Both
    // callers in the app have a `Matrix` above the dialog and never get here.
    // When this is fixed, the dialog should list the rooms instead: change
    // this test to expect that.
    testWidgets('given clients and a store, it mounts its own Matrix but '
        'still fails to build (today)', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await syncJoinedRoom(tester, client, _roomId, name: 'Forge Group');
      final store = await initFakeAppSettings();
      await pumpWithoutMatrix(
        tester,
        _opener([TextShareItem('Hello')], clients: [client], store: store),
      );

      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(
        tester.takeException(),
        isA<ProviderNotFoundException>().having(
          (e) => e.valueType,
          'the type looked for',
          MatrixState,
        ),
      );
      expect(find.byType(Matrix), findsOneWidget);
      expect(find.text('Forge Group'), findsNothing);

      // Take the broken dialog down before the test ends.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
      tester.takeException();
    });
  });
}
