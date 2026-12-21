// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// A browser could end up holding two signed-in sessions for the same Matrix
// account (a second sign-in finished silently through Auth0 while the first
// was still active). The account menu then listed the member twice.
// duplicateSessionNames picks the sessions ClientManager.getClients drops.

import 'package:fluffychat/metal/utils/duplicate_sessions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  StoredSession s(String name, String? userId, {bool loggedIn = true}) =>
      (name: name, userId: userId, loggedIn: loggedIn);

  test('keeps the first session of an account and drops later ones', () {
    expect(
      duplicateSessionNames([
        s('FluffyChat web', '@jalal:metal.men'),
        s('FluffyChat-1783351717733', '@jalal:metal.men'),
      ]),
      ['FluffyChat-1783351717733'],
    );
  });

  test('drops every extra session of the same account', () {
    expect(
      duplicateSessionNames([
        s('a', '@jalal:metal.men'),
        s('b', '@jalal:metal.men'),
        s('c', '@jalal:metal.men'),
      ]),
      ['b', 'c'],
    );
  });

  test('keeps sessions of different accounts', () {
    expect(
      duplicateSessionNames([
        s('a', '@jalal:metal.men'),
        s('b', '@jalal1:metal.men'),
      ]),
      isEmpty,
    );
  });

  test('ignores signed-out sessions and sessions without a user', () {
    expect(
      duplicateSessionNames([
        s('a', '@jalal:metal.men', loggedIn: false),
        s('b', '@jalal:metal.men'),
        s('c', null),
        s('d', null),
      ]),
      isEmpty,
    );
  });

  test('no sessions, nothing to drop', () {
    expect(duplicateSessionNames([]), isEmpty);
  });
}
