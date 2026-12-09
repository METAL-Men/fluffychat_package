// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Tests for what METAL changed in lib/widgets/mxc_image.dart: an image whose
// attachment cannot be loaded keeps its placeholder, and the error goes to
// the log. Upstream lets it escape as an unhandled async error. The chat's
// image bubble, the chat-search images tab and the image viewer all show an
// event's image through this widget (`MxcImage(event: …)`).

import 'package:fluffychat/widgets/mxc_image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

import '../helpers/fake_rooms.dart';
import '../helpers/pump_matrix.dart';

const _roomId = '!forge:metal.men';
const _placeholderKey = ValueKey('mxc_image_test_placeholder');

void main() {
  group('CHAT-6 an image whose attachment cannot be loaded', () {
    testWidgets('keeps its placeholder, with no unhandled error', (
      tester,
    ) async {
      final client = await pumpLoggedInClient(tester);
      final room = await syncJoinedRoom(tester, client, _roomId);
      // The fake server has no such file, so the download throws.
      final event = Event.fromJson(
        fakeEvent(EventTypes.Message, {
          'msgtype': MessageTypes.Image,
          'body': 'holiday.png',
          'url': 'mxc://metal.men/holiday',
          'info': <String, Object?>{},
        }),
        room,
      );

      await pumpMatrix(
        tester,
        [client],
        child: Scaffold(
          body: Center(
            child: MxcImage(
              event: event,
              width: 200,
              height: 150,
              // As the image viewer asks for it: the file itself.
              isThumbnail: false,
              placeholder: (_) => const SizedBox(key: _placeholderKey),
            ),
          ),
        ),
      );
      await pumpWithRequests(tester);

      expect(tester.takeException(), isNull);
      expect(find.byKey(_placeholderKey), findsWidgets);
      expect(
        find.descendant(
          of: find.byType(MxcImage),
          matching: find.byType(Image),
        ),
        findsNothing,
      );
    });
  });
}
