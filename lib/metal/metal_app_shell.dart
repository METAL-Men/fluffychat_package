// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/metal/models/metal_member.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:matrix/matrix.dart';
import 'package:shared_preferences/shared_preferences.dart';

// How METAL Connect's main starts the app, so that the fork's own main (and
// with it the fork's integration tests) starts it the same way.

/// Opens Hive for the METAL member cache (`MetalApi`).
Future<void> initMetalHive() async {
  await Hive.initFlutter();
  final adapter = MetalMemberAdapter();
  if (!Hive.isAdapterRegistered(adapter.typeId)) {
    Hive.registerAdapter(adapter);
  }
}

// METAL: a function, not a widget class, because main() calls it once to
// wrap the app; it has no state or rebuilds of its own.
// ignore: avoid-returning-widgets
/// Puts `Matrix` and the GoRouter above [app]. `FluffyChatApp` has its own
/// `Matrix`, under a Navigator that dialogs open on; those dialogs find
/// `Matrix` and the router only through these.
///
/// This `Matrix` is passive (`listensToClients: false`): `FluffyChatApp`'s own
/// one handles the clients, so subscribing here too would handle every client
/// event twice. A dialog that asks it for `backgroundPush` gets null.
Widget metalAppShell({
  required List<Client> clients,
  required SharedPreferences store,
  required GoRouter router,
  required Widget app,
}) => Matrix(
  clients: clients,
  store: store,
  listensToClients: false,
  child: InheritedGoRouter(goRouter: router, child: app),
);
