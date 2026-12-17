// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Tests for what the chat list does with content shared in from another app
// (`_processIncomingSharedMedia` in lib/pages/chat_list/chat_list.dart).
//
// Share-ins only arrive on Android and iOS (`PlatformInfos.isMobile` reads
// dart:io), so the tests hand the shared files to the page through
// `ChatListController.debugProcessIncomingSharedMedia`.
//
// What the share dialog then does with the items (pick a room, go to it) is
// lib/widgets/share_scaffold_dialog.dart and is tested with that file. The
// last group here is the hand-over: the chat list gives the dialog its
// clients, its store and its own context, and the dialog goes to the chosen
// room with them.

import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/pages/chat_list/chat_list.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:fluffychat/widgets/share_scaffold_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../helpers/fake_rooms.dart';
import '../helpers/pump_matrix.dart';

const _roomId = '!forge:metal.men';

SharedMediaFile _text(String text) =>
    SharedMediaFile(path: text, type: SharedMediaType.text);

SharedMediaFile _url(String url) =>
    SharedMediaFile(path: url, type: SharedMediaType.url);

SharedMediaFile _image(String path) => SharedMediaFile(
  path: path,
  type: SharedMediaType.image,
  mimeType: 'image/png',
);

/// Mounts the chat list on a phone-sized screen and hands it [files] as a
/// share-in. Returns the share dialogs that are open afterwards, oldest first.
Future<List<ShareScaffoldDialog>> _shareIn(
  WidgetTester tester,
  List<SharedMediaFile> files,
) async {
  final client = await pumpLoggedInClient(tester);
  usePhoneScreen(tester);
  await pumpMatrixRouter(tester, [
    client,
  ], home: const ChatList(activeChat: null));
  await pumpWithRequests(tester);

  tester
      .state<ChatListController>(find.byType(ChatList))
      .debugProcessIncomingSharedMedia(files);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));

  return tester
      .widgetList<ShareScaffoldDialog>(
        find.byType(ShareScaffoldDialog, skipOffstage: false),
      )
      .toList();
}

/// The chat list limits its rebuilds with one-second timers, so the page is
/// taken down after the test body.
const _testChatList = testWidgetsThenUnmount;

void main() {
  group('a share-in through the chat list', () {
    _testChatList('opens the share dialog with a shared text', (tester) async {
      final dialogs = await _shareIn(tester, [_text('See you at the forge')]);

      expect(dialogs, hasLength(1));
      expect(dialogs.single.items, hasLength(1));
      expect(
        (dialogs.single.items.single as TextShareItem).value,
        'See you at the forge',
      );
    });

    _testChatList('opens the share dialog with a shared web link', (
      tester,
    ) async {
      final dialogs = await _shareIn(tester, [
        _url('https://example.org/article'),
      ]);

      expect(dialogs, hasLength(1));
      expect(
        (dialogs.single.items.single as TextShareItem).value,
        'https://example.org/article',
      );
    });

    _testChatList('opens the share dialog with shared files, without the '
        'file:// prefix', (tester) async {
      final dialogs = await _shareIn(tester, [
        _image('file:///tmp/forge.png'),
        _image('/tmp/anvil.png'),
      ]);

      expect(dialogs, hasLength(1));
      final items = dialogs.single.items.cast<FileShareItem>();
      expect(items.map((item) => item.value.path), [
        '/tmp/forge.png',
        '/tmp/anvil.png',
      ]);
      expect(items.first.value.mimeType, 'image/png');
    });

    _testChatList('shares text and files in two dialogs, the text first', (
      tester,
    ) async {
      final dialogs = await _shareIn(tester, [
        _image('/tmp/forge.png'),
        _text('See you at the forge'),
      ]);

      expect(dialogs, hasLength(2));
      expect(dialogs.first.items.single, isA<TextShareItem>());
      expect(dialogs.last.items.single, isA<FileShareItem>());
    });

    _testChatList('does not open the share dialog for links into the app', (
      tester,
    ) async {
      final dialogs = await _shareIn(tester, [
        _text('men.metal://chat/!forge:metal.men'),
        _text('men.metal://login'),
        _text('matrix:r/forge:metal.men'),
        _text('#forge:metal.men'),
        _text('@ada:metal.men'),
        _text('!forge:metal.men'),
        _url('https://connect.metal.men/#/rooms/!forge:metal.men'),
        _url('https://matrix.to/#/#forge:metal.men'),
      ]);

      expect(dialogs, isEmpty);
    });

    _testChatList('leaves a link into the app out of what is shared', (
      tester,
    ) async {
      final dialogs = await _shareIn(tester, [
        _url('https://matrix.to/#/#forge:metal.men'),
        _text('See you at the forge'),
      ]);

      expect(dialogs, hasLength(1));
      expect(
        dialogs.single.items.map((item) => (item as TextShareItem).value),
        ['See you at the forge'],
      );
    });
  });

  group('the share dialog a share-in opens', () {
    /// Shares [files] in to a chat list that knows one room, and returns the
    /// router. `opened` is filled in when the router opens the room.
    Future<GoRouter> shareInWithRoom(
      WidgetTester tester,
      List<SharedMediaFile> files,
      List<Object?> opened,
    ) async {
      final client = await pumpLoggedInClient(tester);
      await syncJoinedRoom(tester, client, _roomId, name: 'Forge Group');
      usePhoneScreen(tester);
      final router = await pumpMatrixRouter(
        tester,
        [client],
        home: const ChatList(activeChat: null),
        routes: [
          GoRoute(
            path: '/rooms/:roomid',
            builder: (context, state) {
              opened.add(state.extra);
              return const Scaffold(body: Text('the room'));
            },
          ),
        ],
      );
      await pumpWithRequests(tester);

      tester
          .state<ChatListController>(find.byType(ChatList))
          .debugProcessIncomingSharedMedia(files);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      return router;
    }

    /// Checks that [dialog] holds what the chat list has, then chooses the
    /// room in it and confirms.
    Future<void> expectHandOverThenForward(
      WidgetTester tester,
      ShareScaffoldDialog dialog, {
      required bool confirm,
    }) async {
      final chatList = tester.state<ChatListController>(find.byType(ChatList));
      final matrix = Matrix.of(chatList.context);
      expect(dialog.clients, same(matrix.widget.clients));
      expect(dialog.store, same(matrix.store));
      expect(dialog.outerContext, same(chatList.context));

      final inDialog = find.byType(ShareScaffoldDialog);
      final l10n = L10n.of(tester.element(inDialog));
      // Since upstream v2.11.6 a chat list row with someone typing (the fake
      // server's room has one) shows a never-ending TypingAnimation, so
      // pumpAndSettle would not return: pump a fixed two seconds instead.
      Future<void> settle() async {
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      await tester.tap(
        find.descendant(of: inDialog, matching: find.text('Forge Group')),
      );
      await settle();
      await tester.tap(find.widgetWithText(ElevatedButton, l10n.forward));
      await settle();
      if (confirm) {
        // Text items need a confirmation first.
        await tester.tap(find.text(l10n.forward).last);
        await settle();
      }
    }

    _testChatList('for a text gets the chat list\'s clients, store and '
        'context, and goes to the chosen room with the text', (tester) async {
      final opened = <Object?>[];
      final router = await shareInWithRoom(tester, [
        _text('See you at the forge'),
      ], opened);
      final dialog = tester.widget<ShareScaffoldDialog>(
        find.byType(ShareScaffoldDialog),
      );

      await expectHandOverThenForward(tester, dialog, confirm: true);

      expect(routerLocation(router).toString(), '/rooms/$_roomId');
      expect(opened.single, same(dialog.items));
      expect(find.byType(ShareScaffoldDialog), findsNothing);
    });

    _testChatList('for a file gets them too, and goes to the chosen room '
        'with the file', (tester) async {
      final opened = <Object?>[];
      final router = await shareInWithRoom(tester, [
        _image('/tmp/forge.png'),
      ], opened);
      final dialog = tester.widget<ShareScaffoldDialog>(
        find.byType(ShareScaffoldDialog),
      );

      await expectHandOverThenForward(tester, dialog, confirm: false);

      expect(routerLocation(router).toString(), '/rooms/$_roomId');
      expect(opened.single, same(dialog.items));
      expect(find.byType(ShareScaffoldDialog), findsNothing);
    });
  });
}
