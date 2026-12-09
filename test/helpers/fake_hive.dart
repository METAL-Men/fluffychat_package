// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Test harness: gives Hive a throwaway directory, so pages that read the
// METAL member cache (MetalApi) can be mounted.

import 'dart:io';

import 'package:fluffychat/metal/models/metal_member.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
// hive comes in through hive_flutter.
// ignore: depend_on_referenced_packages
import 'package:hive/hive.dart';

import 'pump_matrix.dart';

/// The box `MetalApi` keeps members in (`AppConfig.metalMembersHiveBox`).
const _memberBox = 'metalMembers';

/// Does what `main.dart` does for Hive, against a temporary directory that is
/// deleted when the test ends.
///
/// Without it, `MetalApi().fetchMetalMemberProfile` fails inside Hive in a way
/// the caller cannot catch (Hive also completes an internal future with the
/// error), and the test fails with a HiveError. The chat page calls it from
/// `initState`.
///
/// The member box starts empty, so the profile is then requested over HTTP.
/// In a widget test that request gets Flutter's stock 400 answer unless the
/// test supplies a client with `http.runWithClient`; the callers under test
/// treat that as "no profile".
///
/// A test that needs the profile to arrive uses [testWidgetsWithFakeHive]
/// instead of calling this.
void initFakeHive() {
  final dir = Directory.systemTemp.createTempSync('metal_connect_test_hive');
  Hive.init(dir.path);
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(MetalMemberAdapter());
  }
  addTearDown(() async {
    await Hive.close();
    try {
      dir.deleteSync(recursive: true);
    } on FileSystemException {
      // Windows can hold the lock file a moment longer; the directory is in
      // the system temp folder either way.
    }
  });
}

/// Takes the widget tree down and lets the reads of the member box that are
/// still under way finish.
///
/// Opening a Hive box is a chain of file operations, and each needs a trip to
/// the real event loop that only [pumpWithRequests] gives it. If a test ends
/// while a box is half open, Hive goes on waiting for that box in every later
/// test of the file: `Hive.openBox` never returns there, and no profile is
/// ever read or requested. `MetalApi` opens and closes the box on every call,
/// so "quiet" is taken to be twenty rounds in a row with the box closed.
/// Fails the test if that has not happened after 300 rounds.
Future<void> settleFakeHive(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  var quietRounds = 0;
  for (var i = 0; i < 300 && quietRounds < 20; i++) {
    await pumpWithRequests(tester, rounds: 1);
    quietRounds = Hive.isBoxOpen(_memberBox) ? 0 : quietRounds + 1;
  }
  expect(
    quietRounds,
    20,
    reason:
        'the METAL member box was still being opened and closed after 300 '
        'rounds; later tests in this file would hang on Hive.openBox',
  );
}

/// `testWidgets` with [initFakeHive] before [body] and [settleFakeHive] after
/// it, whether it passed or failed: for tests in which the METAL member
/// profile must really be read (the profile dialog, Settings > Profile).
void testWidgetsWithFakeHive(
  String description,
  Future<void> Function(WidgetTester tester) body,
) => testWidgets(description, (tester) {
  initFakeHive();
  return runThenCleanUp(() => body(tester), () => settleFakeHive(tester));
});
