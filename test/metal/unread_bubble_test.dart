// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Characterization tests for the chat list's unread dot
// (lib/pages/chat_list/unread_bubble.dart). Row ids refer to
// docs/testing/metal-test-map.md.

// The package comes in through the fluffychat dependency.
// ignore_for_file: depend_on_referenced_packages

import 'package:fluffychat/pages/chat_list/unread_bubble.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

import '../helpers/fake_rooms.dart';
import '../helpers/pump_matrix.dart';

const _roomId = '!dots:metal.men';

final _theme = ThemeData(
  colorScheme: const ColorScheme.light(
    onSurface: Color(0xFF101112),
    surface: Color(0xFFF1F2F3),
    error: Color(0xFFE10000),
    onError: Color(0xFFFFFFE1),
  ),
);

Future<void> _pumpBubble(WidgetTester tester, Room room) => tester.pumpWidget(
  MaterialApp(
    theme: _theme,
    home: Center(child: UnreadBubble(room: room)),
  ),
);

BoxDecoration _decoration(WidgetTester tester) =>
    tester
            .widget<AnimatedContainer>(
              find.descendant(
                of: find.byType(UnreadBubble),
                matching: find.byType(AnimatedContainer),
              ),
            )
            .decoration!
        as BoxDecoration;

Finder get _label =>
    find.descendant(of: find.byType(UnreadBubble), matching: find.byType(Text));

void main() {
  test('LIST-1 bubbleSize is 20', () {
    expect(UnreadBubble.bubbleSize, 20.0);
  });

  testWidgets('LIST-1 an unread room without a count gets a 20×20 dot', (
    tester,
  ) async {
    final client = await pumpLoggedInClient(tester);
    final room = await syncJoinedRoom(
      tester,
      client,
      _roomId,
      markedUnread: true,
    );
    expect(room.isUnread, isTrue);
    expect(room.notificationCount, 0);

    await _pumpBubble(tester, room);

    expect(tester.getSize(find.byType(UnreadBubble)), const Size(20, 20));
  });

  testWidgets('LIST-1 a room with 3 notifications gets a 20×20 dot', (
    tester,
  ) async {
    final client = await pumpLoggedInClient(tester);
    final room = await syncJoinedRoom(
      tester,
      client,
      _roomId,
      notificationCount: 3,
    );
    expect(room.notificationCount, 3);

    await _pumpBubble(tester, room);

    expect(tester.getSize(find.byType(UnreadBubble)), const Size(20, 20));
  });

  testWidgets('LIST-1 a two-digit count widens the dot but keeps it 20 high', (
    tester,
  ) async {
    final client = await pumpLoggedInClient(tester);
    final room = await syncJoinedRoom(
      tester,
      client,
      _roomId,
      notificationCount: 12,
    );

    await _pumpBubble(tester, room);

    expect(tester.getSize(find.byType(UnreadBubble)), const Size(31, 20));
  });

  testWidgets('LIST-1 a read room has no dot', (tester) async {
    final client = await pumpLoggedInClient(tester);
    final room = await syncJoinedRoom(tester, client, _roomId);
    expect(room.isUnread, isFalse);
    expect(room.hasNewMessages, isFalse);

    await _pumpBubble(tester, room);

    expect(tester.getSize(find.byType(UnreadBubble)), Size.zero);
  });

  testWidgets('LIST-2 a dot without a count is onSurface and shows no '
      'number', (tester) async {
    final client = await pumpLoggedInClient(tester);
    final room = await syncJoinedRoom(
      tester,
      client,
      _roomId,
      markedUnread: true,
    );

    await _pumpBubble(tester, room);

    expect(_decoration(tester).color, _theme.colorScheme.onSurface);
    expect(_label, findsNothing);
    expect(find.text('0'), findsNothing);
  });

  testWidgets('LIST-2 a count is written in the surface colour on an '
      'onSurface dot', (tester) async {
    final client = await pumpLoggedInClient(tester);
    final room = await syncJoinedRoom(
      tester,
      client,
      _roomId,
      notificationCount: 3,
    );

    await _pumpBubble(tester, room);

    expect(_decoration(tester).color, _theme.colorScheme.onSurface);
    final label = tester.widget<Text>(_label);
    expect(label.data, '3');
    expect(label.style!.color, _theme.colorScheme.surface);
  });

  testWidgets('LIST-2 a highlighted room gets an error-coloured dot with an '
      'onError number', (tester) async {
    final client = await pumpLoggedInClient(tester);
    final room = await syncJoinedRoom(
      tester,
      client,
      _roomId,
      notificationCount: 2,
      highlightCount: 1,
    );
    expect(room.highlightCount, 1);

    await _pumpBubble(tester, room);

    expect(_decoration(tester).color, _theme.colorScheme.error);
    final label = tester.widget<Text>(_label);
    expect(label.data, '2');
    expect(label.style!.color, _theme.colorScheme.onError);
  });
}
