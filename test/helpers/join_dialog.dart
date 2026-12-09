// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Test harness: reads the join dialog
// (lib/widgets/adaptive_dialogs/public_room_dialog.dart).

import 'package:fluffychat/widgets/adaptive_dialogs/public_room_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The name at the top of the join dialog: its only 16-point text.
String? joinDialogName(WidgetTester tester) => tester
    .widgetList<Text>(
      find.descendant(
        of: find.byType(PublicRoomDialog),
        matching: find.byType(Text),
      ),
    )
    .singleWhere((text) => text.style?.fontSize == 16)
    .data;
