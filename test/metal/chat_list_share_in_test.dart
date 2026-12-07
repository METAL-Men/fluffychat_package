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
// lib/widgets/share_scaffold_dialog.dart and is tested with that file.

import 'package:fluffychat/pages/chat_list/chat_list.dart';
import 'package:fluffychat/widgets/share_scaffold_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../helpers/pump_matrix.dart';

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
}
