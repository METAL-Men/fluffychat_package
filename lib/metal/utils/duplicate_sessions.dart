// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

/// One stored Matrix session, as ClientManager.getClients sees it after
/// restoring it.
typedef StoredSession = ({String name, String? userId, bool loggedIn});

/// Names of the sessions to drop because an earlier signed-in session in
/// [sessions] is for the same Matrix account.
///
/// METAL Connect has one account per device, but a browser could keep two
/// signed-in sessions for the same member (a second sign-in that finished
/// silently through Auth0 while the first was still active), and the account
/// menu then listed the member twice. [sessions] is in stored order, so the
/// oldest session of an account is the one kept. Signed-out sessions and
/// sessions without a user are left to the existing clean-up.
List<String> duplicateSessionNames(Iterable<StoredSession> sessions) {
  final seenUserIds = <String>{};
  final duplicates = <String>[];
  for (final session in sessions) {
    final userId = session.userId;
    if (!session.loggedIn || userId == null) continue;
    if (!seenUserIds.add(userId)) duplicates.add(session.name);
  }
  return duplicates;
}
