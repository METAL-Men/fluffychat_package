// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Test harness: a logged-in Matrix client that talks to the SDK's
// FakeMatrixApi instead of a server.
//
// Modelled on upstream FluffyChat's test/utils/test_client.dart (v2.11.6),
// minus vodozemac: METAL Connect ships with AppConfig.canEncrypt == false, so
// the client is built without an Olm account and Client.encryption stays null.
//
// These packages come in through the fluffychat dependency.
// ignore_for_file: depend_on_referenced_packages

import 'dart:async';

import 'package:fluffychat/config/setting_keys.dart';
import 'package:fluffychat/utils/platform_infos.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:matrix/matrix.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The user the fake client is logged in as.
const fakeUserId = '@test:fakeServer.notExisting';

/// A joined room in FakeMatrixApi's canned first sync. It has the canonical
/// alias [fakeRoomAlias] and is the direct chat with [fakeDirectChatUserId].
const fakeRoomId = '!726s6s6q:example.com';
const fakeRoomAlias = '#famedlyContactDiscovery:fakeServer.notExisting';
const fakeDirectChatUserId = '@bob:example.com';

class _FakeNotifications extends FlutterLocalNotificationsPlatform {}

var _databaseCounter = 0;

/// A [Client] that can say it supports end-to-end encryption without having
/// an Olm account.
///
/// The SDK decides by itself whether a new room is encrypted when the caller
/// leaves `enableEncryption` out: "yes, if this client can encrypt" (and, for
/// a direct chat, "if the other user has keys"). A client that cannot encrypt
/// therefore never sends `m.room.encryption`, whatever the app passes, and a
/// test of "created unencrypted" could not fail. With [claimsEncryption] on,
/// the SDK's default is "encrypt", so the room is only unencrypted if the app
/// says `enableEncryption: false`, as METAL does through
/// `AppConfig.canEncrypt`.
///
/// Nothing is really encrypted: `Client.encryption` stays null.
class _FakeClient extends Client {
  _FakeClient(
    super.clientName, {
    super.httpClient,
    required super.database,
    super.supportedLoginTypes,
  });

  bool claimsEncryption = false;

  @override
  bool get encryptionEnabled => claimsEncryption || super.encryptionEnabled;

  @override
  Future<bool> userOwnsEncryptionKeys(UserId userId) async =>
      claimsEncryption || await super.userOwnsEncryptionKeys(userId);
}

/// Passes every request on to [_inner] except `/sync`, which is never
/// answered.
class _HeldSyncApi extends http.BaseClient {
  _HeldSyncApi(this._inner);

  final http.Client _inner;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      request.url.path.endsWith('/sync')
      ? Completer<http.StreamedResponse>().future
      : _inner.send(request);
}

/// Initialises [AppSettings], which the fork's `Matrix` widget reads when it
/// is mounted, and returns its store. [fakeLoggedInClient] calls this; a test
/// that mounts `Matrix` without a client calls it directly.
///
/// `AppSettings.init` only does its work the first time it is called in a
/// test file: after that it hands back the same store, with whatever earlier
/// tests wrote to it. So this also registers [resetFakeAppSettings] to run
/// when the current test ends. Every test therefore starts with the settings
/// of a fresh install, and a setting a test changes lasts until that test
/// ends, however often this is called in between (`pumpMatrix` and
/// `pumpMatrixRouter` call it too).
///
/// Call it from a test body or `setUp`, not from `setUpAll`.
Future<SharedPreferences> initFakeAppSettings() async {
  SharedPreferences.setMockInitialValues({});
  FlutterLocalNotificationsPlatform.instance = _FakeNotifications();
  final store = await AppSettings.init(loadWebConfigFile: false);
  addTearDown(resetFakeAppSettings);
  return store;
}

/// Puts every [AppSettings] value back to what a fresh install has: the store
/// is emptied, then given the one value `AppSettings.init` writes on first
/// start (`sendOnEnter`, on unless the platform is mobile).
///
/// [initFakeAppSettings] runs this at the end of each test. Call it directly
/// to go back to the defaults in the middle of a test.
Future<void> resetFakeAppSettings() async {
  final store = AppSettings.store;
  await store.clear();
  await store.setBool(AppSettings.sendOnEnter.key, !PlatformInfos.isMobile);
}

/// Returns a logged-in [Client] backed by [FakeMatrixApi].
///
/// The first sync has been processed, so [Client.rooms] holds the fake
/// server's rooms (see [fakeRoomId]). The sync loop is then switched off, so
/// no timer is left running when a widget test ends; a test that needs more
/// syncs calls `client.oneShotSync()` or `client.handleSync(...)` itself.
/// A sync request that was already on its way is aborted, so nothing arrives
/// on `client.onSync` unless the test asks for it.
/// Vodozemac is never initialised, so `client.encryptionEnabled` is false.
///
/// In a `testWidgets` body, create it outside the fake clock:
/// `final client = (await tester.runAsync(fakeLoggedInClient))!;`
/// Requests the client sends later also need the real event loop; see
/// `pumpWithRequests` in pump_matrix.dart.
///
/// Also calls [initFakeAppSettings].
///
/// The fake server's routes can be changed per test through
/// `FakeMatrixApi.currentApi!.api`, and the requests it received read from
/// `FakeMatrixApi.calledEndpoints`. Both belong to the client created last.
///
/// With [holdFirstSync], the server never answers `/sync`: the client is
/// logged in but still waiting for its first sync, so it has no rooms and
/// `client.prevBatch` is null. Rooms fed in with `client.handleSync(...)` then
/// look like a first sync that is still being worked through.
///
/// With [claimEncryption], the client says it supports encryption and that
/// every user has encryption keys, from the moment it is returned (login and
/// the first sync run without the claim). Use it for tests that a room is
/// created unencrypted: without it they pass whatever the app does. It still
/// cannot encrypt, so do not send messages to an encrypted room with it.
Future<Client> fakeLoggedInClient({
  bool holdFirstSync = false,
  bool claimEncryption = false,
}) async {
  await initFakeAppSettings();

  sqfliteFfiInit();
  final api = FakeMatrixApi();
  final client = _FakeClient(
    'METAL Connect Test ${_databaseCounter++}',
    httpClient: holdFirstSync ? _HeldSyncApi(api) : api,
    database: await MatrixSdkDatabase.init(
      'metal_connect_test',
      database: await databaseFactoryFfiNoIsolate.openDatabase(
        inMemoryDatabasePath,
      ),
      sqfliteFactory: databaseFactoryFfiNoIsolate,
    ),
    supportedLoginTypes: {
      AuthenticationTypes.password,
      AuthenticationTypes.sso,
    },
  );
  await client.init(
    newHomeserver: Uri.parse('https://fakeServer.notExisting'),
    newDeviceID: const DeviceId('ABCD1234'),
    newDeviceName: 'METAL Connect Test',
    newToken: '1234',
    newUserID: const UserId(fakeUserId),
    waitForFirstSync: !holdFirstSync,
  );
  // Switching the loop off does not stop a long-poll that is already in
  // flight; abortSync drops its answer, so no further onSync event arrives.
  client.backgroundSync = false;
  if (!holdFirstSync) await client.abortSync();
  client.claimsEncryption = claimEncryption;
  return client;
}
