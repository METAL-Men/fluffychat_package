// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Characterization tests for the member profile dialog
// (lib/widgets/adaptive_dialogs/user_dialog.dart), which gets its METAL
// details through lib/metal/widgets/metal_member_builder.dart and
// MetalUtils.getMemberInfoAsListofTiles. Row ids refer to
// docs/testing/metal-test-map.md.
//
// The dialog is opened the way the app opens it, with `UserDialog.show`. The
// METAL backend is answered by a MockClient.
//
// The last two groups are about where the dialog opens: METAL's
// showMatrixDialog fix (it also opens where `Matrix` is below the navigator),
// and the tree METAL Connect starts with (metalAppShell), where the dialog's
// buttons find the router. The fork's emulator flow CHAT-15 needs both.

// url_launcher_platform_interface comes in through url_launcher.
// ignore_for_file: depend_on_referenced_packages

import 'dart:convert';

import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/metal/metal_app_shell.dart';
import 'package:fluffychat/utils/url_launcher.dart';
import 'package:fluffychat/widgets/adaptive_dialogs/adaptive_dialog_action.dart';
import 'package:fluffychat/widgets/adaptive_dialogs/user_dialog.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../helpers/fake_client.dart';
import '../helpers/fake_hive.dart';
import '../helpers/fake_url_launcher.dart';
import '../helpers/pump_matrix.dart';

const _carol = '@carol:metal.men';
const _newRoomId = '!newdm:metal.men';
const _createRoomRoute = '/client/v3/createRoom';

const _carolDetails = {
  'email': 'carol@example.com',
  'phone': '+1 555 0100',
  'shortBio': 'Builds bridges.',
  'interest': 'Sailing',
  'linkedin': 'https://www.linkedin.com/in/carol-example',
  'city': 'Seattle',
  'state': 'WA',
  'country': 'USA',
  'roles': ['Member'],
};

/// Requests the METAL backend got.
final _requests = <http.Request>[];

/// Runs [body] with the METAL backend knowing [members] by Matrix id.
Future<T> _withBackend<T>(
  Map<String, Map<String, Object?>> members,
  Future<T> Function() body,
) => http.runWithClient(
  body,
  () => MockClient((request) async {
    _requests.add(request);
    final details = members[request.url.pathSegments.last];
    return details == null
        ? http.Response('not found', 404)
        : http.Response(jsonEncode(details), 200);
  }),
);

/// Opens the dialog for [profile] over a page with one button, and waits for
/// the member's details. Call inside [_withBackend].
Future<GoRouter> _openDialog(
  WidgetTester tester,
  Client client,
  Profile profile,
) async {
  usePhoneScreen(tester);
  _requests.clear();
  final router = await pumpMatrixRouter(
    tester,
    [client],
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => UserDialog.show(context: context, profile: profile),
          child: const Text('open profile'),
        ),
      ),
    ),
    routes: [
      landingRoute('/rooms/:roomid'),
      landingRoute('/rooms/settings/security/ignorelist'),
    ],
  );
  await tester.tap(find.text('open profile'));
  // The details are read through Hive, then asked of the backend.
  await pumpUntil(tester, () => _requests.isNotEmpty);
  await pumpWithRequests(tester);
  return router;
}

L10n _l10n(WidgetTester tester) =>
    L10n.of(tester.element(find.byType(UserDialog)));

/// Title and subtitle of each detail row in the dialog, top to bottom.
List<(String?, String?)> _details(WidgetTester tester) => tester
    .widgetList<ListTile>(
      find.descendant(
        of: find.byType(UserDialog),
        matching: find.byType(ListTile),
      ),
    )
    .map((tile) => ((tile.title! as Text).data, (tile.subtitle as Text?)?.data))
    .toList();

/// The button at the bottom of the dialog (Block, Report and Share above it
/// are built from the same widget).
Finder _chatButton() => find
    .descendant(
      of: find.byType(UserDialog),
      matching: find.byType(AdaptiveDialogInkWell),
    )
    .last;

void main() {
  group('CHAT-25 the member profile dialog', () {
    testWidgetsWithFakeHive(
      'shows bio, interest, e-mail, phone, LinkedIn and location',
      (tester) async {
        final client = await pumpLoggedInClient(tester);

        await _withBackend(
          {_carol: _carolDetails},
          () => _openDialog(
            tester,
            client,
            Profile(userId: const UserId(_carol), displayName: 'Carol Example'),
          ),
        );

        expect(
          find.descendant(
            of: find.byType(UserDialog),
            matching: find.text('Carol Example'),
          ),
          findsOneWidget,
        );
        expect(_details(tester), [
          ('Short Bio', 'Builds bridges.'),
          ('Interest', 'Sailing'),
          ('carol@example.com', null),
          ('+1 555 0100', null),
          ('LinkedIn', 'https://www.linkedin.com/in/carol-example'),
          ('Location', 'Seattle, WA, USA'),
        ]);

        // Asked of the METAL backend by Matrix id, with the token.
        expect(
          _requests.first.url.toString(),
          'https://us-central1-metal-men-8caa8.cloudfunctions.net/api'
          '/matrix/profile/@carol:metal.men',
        );
        expect(
          _requests.first.headers['Authorization'] ==
              'Bearer ${AppConfig.metalMatrixApiToken}',
          isTrue,
        );
      },
    );

    testWidgetsWithFakeHive(
      'leaves out the details a member has not filled in',
      (tester) async {
        final client = await pumpLoggedInClient(tester);

        await _withBackend(
          {
            _carol: {
              'email': 'carol@example.com',
              'city': 'Seattle',
              'country': 'USA',
              'roles': <String>[],
            },
          },
          () => _openDialog(
            tester,
            client,
            Profile(userId: const UserId(_carol)),
          ),
        );

        expect(_details(tester), [
          ('carol@example.com', null),
          ('Location', 'Seattle, USA'),
        ]);
        // With no display name, the localpart of the Matrix id.
        expect(
          find.descendant(
            of: find.byType(UserDialog),
            matching: find.text('carol'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgetsWithFakeHive(
      'e-mail, phone and LinkedIn open mailto:, tel: and the '
      'profile',
      (tester) async {
        final launcher = useFakeUrlLauncher();
        final client = await pumpLoggedInClient(tester);

        await _withBackend({_carol: _carolDetails}, () async {
          await _openDialog(
            tester,
            client,
            Profile(userId: const UserId(_carol)),
          );

          await tester.tap(find.text('carol@example.com'));
          await tester.pump();
          await tester.tap(find.text('+1 555 0100'));
          await tester.pump();
          await tester.ensureVisible(find.text('LinkedIn'));
          await tester.tap(find.text('LinkedIn'));
          await tester.pump();
        });

        expect(launcher.launched, [
          ('mailto:carol@example.com', PreferredLaunchMode.platformDefault),
          ('tel:+1 555 0100', PreferredLaunchMode.platformDefault),
          (
            'https://www.linkedin.com/in/carol-example',
            PreferredLaunchMode.externalApplication,
          ),
        ]);
      },
    );

    testWidgetsWithFakeHive(
      'has no detail rows when METAL does not know the member',
      (tester) async {
        final client = await pumpLoggedInClient(tester);

        await _withBackend(
          {},
          () => _openDialog(
            tester,
            client,
            Profile(userId: const UserId(_carol)),
          ),
        );

        expect(_details(tester), isEmpty);
        expect(_chatButton(), findsOneWidget);
      },
    );

    testWidgetsWithFakeHive(
      '"Create new chat" starts a direct chat, unencrypted, and '
      'opens it',
      (tester) async {
        final directChatsEndpoint =
            '/client/v3/user/${Uri.encodeComponent(fakeUserId)}'
            '/account_data/m.direct';
        // The client says it can encrypt and that Carol has keys, so the SDK
        // would encrypt the chat unless the dialog says not to.
        final client = await pumpLoggedInClient(tester, claimEncryption: true);
        expect(client.encryptionEnabled, isTrue);
        expect(
          await client.userOwnsEncryptionKeys(const UserId(_carol)),
          isTrue,
        );
        // The new room is already known when the server answers createRoom, so
        // the SDK does not have to wait for a sync to deliver it.
        await tester.runAsync(
          () => client.handleSync(
            SyncUpdate.fromJson({
              'next_batch': 'newdm_1',
              'rooms': {
                'join': {_newRoomId: <String, Object?>{}},
              },
            }),
          ),
        );
        final api = FakeMatrixApi.currentApi!.api;
        api['POST']![_createRoomRoute] = (_) => {'room_id': _newRoomId};
        api['PUT']![directChatsEndpoint] = (_) => <String, Object?>{};

        late GoRouter router;
        await _withBackend({_carol: _carolDetails}, () async {
          router = await _openDialog(
            tester,
            client,
            Profile(userId: const UserId(_carol)),
          );
          expect(
            find.descendant(
              of: _chatButton(),
              matching: find.text(_l10n(tester).createNewChat),
            ),
            findsOneWidget,
          );

          await tester.ensureVisible(_chatButton());
          await tester.tap(_chatButton());
          await pumpWithRequests(tester);
          await tester.pumpAndSettle();
        });

        expect(AppConfig.canEncrypt, isFalse);
        final requests = FakeMatrixApi.calledEndpoints[_createRoomRoute]!;
        expect(requests, hasLength(1));
        final body = jsonDecode(requests.single as String) as Map;
        expect(body['invite'], [_carol]);
        expect(body['is_direct'], isTrue);
        // Only because the dialog passes enableEncryption: AppConfig.canEncrypt.
        expect(jsonEncode(body), isNot(contains('m.room.encryption')));

        expect(routerLocation(router).toString(), '/rooms/!newdm:metal.men');
        expect(find.byType(UserDialog), findsNothing);
      },
    );

    testWidgetsWithFakeHive(
      'says "Send a message" when there is a direct chat already',
      (tester) async {
        final client = await pumpLoggedInClient(tester);
        expect(
          client.getDirectChatFromUserId(const UserId(fakeDirectChatUserId)),
          fakeRoomId,
        );

        await _withBackend(
          {},
          () => _openDialog(
            tester,
            client,
            Profile(userId: const UserId(fakeDirectChatUserId)),
          ),
        );

        expect(
          find.descendant(
            of: _chatButton(),
            matching: find.text(_l10n(tester).sendAMessage),
          ),
          findsOneWidget,
        );
      },
    );
  });

  group('CHAT-25 a Matrix link to a member', () {
    testWidgetsWithFakeHive(
      'opened through UrlLauncher shows the member dialog with the METAL '
      'details',
      (tester) async {
        usePhoneScreen(tester);
        final client = await pumpLoggedInClient(tester);
        _requests.clear();

        await _withBackend({_carol: _carolDetails}, () async {
          await pumpMatrixRouter(
            tester,
            [client],
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  // As a tap on the link in a message, a poll or a dialog.
                  onPressed: () => UrlLauncher(
                    context,
                    'https://matrix.to/#/$_carol',
                  ).launchUrl(),
                  child: const Text('open link'),
                ),
              ),
            ),
          );
          await tester.tap(find.text('open link'));
          await pumpUntil(tester, () => _requests.isNotEmpty);
          await pumpWithRequests(tester);
        });

        expect(tester.takeException(), isNull);
        expect(find.byType(UserDialog), findsOneWidget);
        expect(_details(tester), [
          ('Short Bio', 'Builds bridges.'),
          ('Interest', 'Sailing'),
          ('carol@example.com', null),
          ('+1 555 0100', null),
          ('LinkedIn', 'https://www.linkedin.com/in/carol-example'),
          ('Location', 'Seattle, WA, USA'),
        ]);
      },
    );
  });

  group('CHAT-25 where Matrix is below the navigator', () {
    testWidgetsWithFakeHive('the dialog still opens, with Matrix above it', (
      tester,
    ) async {
      usePhoneScreen(tester);
      final client = await pumpLoggedInClient(tester);
      final store = await initFakeAppSettings();
      _requests.clear();
      // `Matrix` is part of the page, so a dialog pushed on the navigator is
      // not below it unless the dialog brings `Matrix` along.
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => Matrix(
              clients: [client],
              store: store,
              child: Scaffold(
                body: Builder(
                  builder: (context) => TextButton(
                    onPressed: () => UserDialog.show(
                      context: context,
                      profile: Profile(
                        userId: const UserId(_carol),
                        displayName: 'Carol Example',
                      ),
                    ),
                    child: const Text('open profile'),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await _withBackend({_carol: _carolDetails}, () async {
        await tester.pumpWidget(
          MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: L10n.localizationsDelegates,
            supportedLocales: L10n.supportedLocales,
          ),
        );
        await pumpL10n(tester);
        await tester.tap(find.text('open profile'));
        await pumpUntil(tester, () => _requests.isNotEmpty);
        await pumpWithRequests(tester);
      });

      expect(tester.takeException(), isNull);
      expect(find.byType(UserDialog), findsOneWidget);
      expect(
        find.ancestor(
          of: find.byType(UserDialog),
          matching: find.byType(Matrix),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(UserDialog),
          matching: find.text('Carol Example'),
        ),
        findsOneWidget,
      );
      expect(_details(tester), isNotEmpty);
    });
  });

  group('CHAT-15 in the tree METAL Connect starts', () {
    // `FluffyChatApp`'s builder puts a Navigator above its own `Matrix`, and
    // the dialog opens on that Navigator: above the router's pages. METAL
    // Connect's main puts `Matrix` and the GoRouter above the whole app
    // (`metalAppShell`), and that is what the dialog's buttons find.
    testWidgetsWithFakeHive('"Create new chat" opens the new chat', (
      tester,
    ) async {
      usePhoneScreen(tester);
      final client = await pumpLoggedInClient(tester);
      await tester.runAsync(
        () => client.handleSync(
          SyncUpdate.fromJson({
            'next_batch': 'shell_1',
            'rooms': {
              'join': {_newRoomId: <String, Object?>{}},
            },
          }),
        ),
      );
      final api = FakeMatrixApi.currentApi!.api;
      api['POST']![_createRoomRoute] = (_) => {'room_id': _newRoomId};
      api['PUT']!['/client/v3/user/${Uri.encodeComponent(fakeUserId)}'
          '/account_data/m.direct'] = (_) =>
          <String, Object?>{};
      final store = await initFakeAppSettings();
      _requests.clear();
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => UserDialog.show(
                    context: context,
                    profile: Profile(userId: const UserId(_carol)),
                  ),
                  child: const Text('open profile'),
                ),
              ),
            ),
          ),
          landingRoute('/rooms/:roomid'),
        ],
      );
      addTearDown(router.dispose);

      await _withBackend({_carol: _carolDetails}, () async {
        await tester.pumpWidget(
          metalAppShell(
            clients: [client],
            store: store,
            router: router,
            app: MaterialApp.router(
              routerConfig: router,
              localizationsDelegates: L10n.localizationsDelegates,
              supportedLocales: L10n.supportedLocales,
              // As in FluffyChatApp: a Navigator above the app's own Matrix.
              builder: (context, child) => Navigator(
                onGenerateRoute: (_) => MaterialPageRoute(
                  builder: (context) =>
                      Matrix(clients: [client], store: store, child: child),
                ),
              ),
            ),
          ),
        );
        await pumpL10n(tester);
        await tester.tap(find.text('open profile'));
        await pumpUntil(tester, () => _requests.isNotEmpty);
        await pumpWithRequests(tester);

        await tester.ensureVisible(_chatButton());
        await tester.tap(_chatButton());
        await pumpWithRequests(tester);
        await tester.pumpAndSettle();
      });

      expect(tester.takeException(), isNull);
      expect(routerLocation(router).toString(), '/rooms/$_newRoomId');
      expect(find.byType(UserDialog), findsNothing);
    });
  });
}
