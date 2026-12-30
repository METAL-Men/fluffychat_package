// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Characterization tests for HtmlMessage
// (lib/pages/chat/events/html_message.dart): the height limit on long
// messages and the pill drawn for a link to a room. Row ids refer to
// docs/testing/metal-test-map.md.

// These packages come in through the fluffychat dependency.
// ignore_for_file: depend_on_referenced_packages

import 'package:fluffychat/config/setting_keys.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/metal/utils/room_name_resolver.dart';
import 'package:fluffychat/pages/chat/events/html_message.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

import '../helpers/fake_client.dart';
import '../helpers/fake_rooms.dart';
import '../helpers/pump_matrix.dart';

const _otherId = '!elsewhere:metal.men';
const _stateRoute = '/client/v3/rooms/!elsewhere%3Ametal.men/state';
const _publicRoomsRoute = '/client/v3/publicRooms?server=metal.men';

/// A plain-text body of [lines] lines, as MessageContent hands it over.
String _body(int lines) =>
    List.generate(lines, (i) => 'Line ${i + 1}').join('\n');

String _roomLink(String id) => '<a href="https://matrix.to/#/$id">$id</a>';

/// Pumps one HtmlMessage below `Matrix` and returns its context.
Future<BuildContext> _pumpHtml(
  WidgetTester tester,
  Client client,
  String html, {
  bool? limitHeight,
}) async {
  final room = client.getRoomById(RoomId(fakeRoomId))!;
  const linkStyle = TextStyle(color: Colors.blue);
  void onOpen(_) {}
  await pumpMatrix(
    tester,
    [client],
    child: Scaffold(
      body: SingleChildScrollView(
        child: limitHeight == null
            ? HtmlMessage(
                html: html,
                room: room,
                fontSize: 16,
                linkStyle: linkStyle,
                onOpen: onOpen,
              )
            : HtmlMessage(
                html: html,
                room: room,
                fontSize: 16,
                linkStyle: linkStyle,
                onOpen: onOpen,
                limitHeight: limitHeight,
              ),
      ),
    ),
  );
  return tester.element(find.byType(HtmlMessage));
}

/// The Text that carries the message.
Text _messageText(WidgetTester tester) => tester.widget<Text>(
  find
      .descendant(of: find.byType(HtmlMessage), matching: find.byType(Text))
      .first,
);

MatrixPill _pill(WidgetTester tester) =>
    tester.widget<MatrixPill>(find.byType(MatrixPill));

void main() {
  setUp(RoomNameResolver.clearCache);
  tearDown(RoomNameResolver.clearCache);

  group('CHAT-5 limitHeight', () {
    testWidgets('true caps an 80-line message at the configured line count', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      final context = await _pumpHtml(
        tester,
        client,
        _body(80),
        limitHeight: true,
      );

      // Upstream v2.11.6 raised the default from 25 to 50.
      expect(AppSettings.messagePreviewMaxLines.value, 50);
      final maxLines = _messageText(tester).maxLines;
      expect(maxLines, isNotNull);
      expect(maxLines, lessThanOrEqualTo(50));
      expect(maxLines, 50);
      expect(_messageText(tester).overflow, TextOverflow.ellipsis);
      expect(find.text(L10n.of(context).showMore), findsOneWidget);
    });

    testWidgets('is on unless switched off', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await _pumpHtml(tester, client, _body(80));

      expect(
        tester.widget<HtmlMessage>(find.byType(HtmlMessage)).limitHeight,
        isTrue,
      );
      expect(_messageText(tester).maxLines, 50);
    });

    testWidgets('false leaves the message uncapped, with no "show more"', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      final context = await _pumpHtml(
        tester,
        client,
        _body(80),
        limitHeight: false,
      );

      expect(_messageText(tester).maxLines, isNull);
      expect(find.text(L10n.of(context).showMore), findsNothing);
      expect(find.byType(TextButton), findsNothing);
    });

    testWidgets('"show more" lifts the cap and "show less" puts it back', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      final context = await _pumpHtml(
        tester,
        client,
        _body(80),
        limitHeight: true,
      );
      final l10n = L10n.of(context);

      // 50 capped lines put the button below the test window.
      await tester.ensureVisible(find.text(l10n.showMore));
      await tester.tap(find.text(l10n.showMore));
      await tester.pumpAndSettle();
      expect(_messageText(tester).maxLines, isNull);
      expect(find.text(l10n.showLess), findsOneWidget);

      await tester.ensureVisible(find.text(l10n.showLess));
      await tester.tap(find.text(l10n.showLess));
      await tester.pumpAndSettle();
      expect(_messageText(tester).maxLines, 50);
      expect(find.text(l10n.showMore), findsOneWidget);
    });

    testWidgets('a message that fits is not capped', (tester) async {
      final client = await pumpLoggedInClient(tester);
      await _pumpHtml(tester, client, _body(50), limitHeight: true);

      expect(_messageText(tester).maxLines, isNull);
      expect(find.byType(TextButton), findsNothing);
    });

    testWidgets('follows the "message preview lines" setting; 0 means no cap', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      addTearDown(
        () => AppSettings.store.remove(AppSettings.messagePreviewMaxLines.key),
      );

      await AppSettings.messagePreviewMaxLines.setItem(5);
      await _pumpHtml(tester, client, _body(40), limitHeight: true);
      expect(_messageText(tester).maxLines, 5);

      await AppSettings.messagePreviewMaxLines.setItem(0);
      await tester.pumpWidget(const SizedBox());
      await _pumpHtml(tester, client, _body(40), limitHeight: true);
      expect(_messageText(tester).maxLines, isNull);
      expect(find.byType(TextButton), findsNothing);
    });
  });

  group('CHAT-4 a link to a room', () {
    testWidgets('the member is in shows the room name in the pill', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      await syncJoinedRoom(
        tester,
        client,
        '!known:metal.men',
        name: 'Iron Circle',
      );

      await _pumpHtml(tester, client, _roomLink('!known:metal.men'));

      expect(_pill(tester).name, 'Iron Circle');
      expect(_pill(tester).uri, 'https://matrix.to/#/!known:metal.men');
    });

    testWidgets('the member is not in shows the name from the room state', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      FakeMatrixApi.currentApi!.api['GET']![_stateRoute] = (_) => [
        fakeEvent(EventTypes.RoomName, {'name': 'Forge Group'}, stateKey: ''),
      ];

      await _pumpHtml(tester, client, 'Join ${_roomLink(_otherId)} tonight');
      // Until the server has answered, the pill shows the id.
      expect(_pill(tester).name, _otherId);

      await pumpWithRequests(tester);

      expect(_pill(tester).name, 'Forge Group');
      expect(_pill(tester).uri, 'https://matrix.to/#/$_otherId');
    });

    testWidgets('the member is not in shows the name from the public-room '
        'list when the state is refused', (tester) async {
      final client = await pumpLoggedInClient(tester);
      FakeMatrixApi.currentApi!.api['POST']![_publicRoomsRoute] = (_) => {
        'chunk': [
          {
            'room_id': _otherId,
            'name': 'Forge Group',
            'num_joined_members': 12,
            'world_readable': false,
            'guest_can_join': false,
          },
        ],
        'total_room_count_estimate': 1,
      };

      await _pumpHtml(tester, client, _roomLink(_otherId));
      await pumpWithRequests(tester);

      expect(_pill(tester).name, 'Forge Group');
      expect(
        FakeMatrixApi.calledEndpoints.keys.where(
          (k) => k == _stateRoute || k == _publicRoomsRoute,
        ),
        [_stateRoute, _publicRoomsRoute],
      );
    });

    testWidgets('that cannot be found anywhere keeps the id in the pill', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);

      await _pumpHtml(tester, client, _roomLink(_otherId));
      await pumpWithRequests(tester);

      expect(_pill(tester).name, _otherId);
    });
  });
}
