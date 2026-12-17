// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Tests for the ⋮ menu of the chat details page
// (lib/pages/chat_details/chat_details_view.dart), which is METAL's
// lib/widgets/chat_settings_popup_menu.dart: METAL ships with encryption off,
// so the menu must not offer "Encryption". The same menu in the chat page's
// app bar is CHAT-11 in chat_page_test.dart.

import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/pages/chat_details/chat_details.dart';
import 'package:fluffychat/widgets/chat_settings_popup_menu.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_rooms.dart';
import '../helpers/pump_matrix.dart';

const _roomId = '!forge:metal.men';

void main() {
  group('the chat details page', () {
    testWidgetsThenUnmount('its ⋮ menu has no "Encryption" entry', (
      tester,
    ) async {
      usePhoneScreen(tester);
      final client = await pumpLoggedInClient(tester);
      await syncJoinedRoom(tester, client, _roomId, name: 'Forge Group');
      await pumpMatrixRouter(
        tester,
        [client],
        home: const ChatDetails(roomId: _roomId),
        routes: [landingRoute('/rooms')],
      );
      await pumpWithRequests(tester);
      final l10n = L10n.of(tester.element(find.byType(ChatDetails)));

      await tester.tap(find.byType(PopupMenuButton<ChatPopupMenuActions>));
      await tester.pumpAndSettle();

      expect(AppConfig.canEncrypt, isFalse);
      final entries = tester
          .widgetList<PopupMenuItem<ChatPopupMenuActions>>(
            find.byType(PopupMenuItem<ChatPopupMenuActions>),
          )
          .map((item) => item.value)
          .toList();
      // No "Chat details" either: the page is the chat details.
      // (Upstream v2.11.6 took "Mute" and "Emote settings" out of this menu.)
      expect(entries, [
        ChatPopupMenuActions.search,
        ChatPopupMenuActions.leave,
      ]);
      expect(find.text(l10n.encryption), findsNothing);
    });
  });
}
