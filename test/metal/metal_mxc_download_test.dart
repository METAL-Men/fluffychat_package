// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Characterization test for the download guard in downloadMxcCached (CFG-20
// in docs/testing/metal-test-map.md in the app repo).

// ignore_for_file: depend_on_referenced_packages

import 'package:fluffychat/utils/client_download_content_extension.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:matrix/matrix.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Client client;
  late List<Uri> requests;

  setUp(() async {
    sqfliteFfiInit();
    requests = [];
    client = Client(
      'METAL mxc download test',
      httpClient: MockClient((request) async {
        requests.add(request.url);
        return http.Response('{"versions":["v1.1"]}', 200);
      }),
      database: await MatrixSdkDatabase.init(
        'metal_mxc_download_test',
        database: await databaseFactoryFfi.openDatabase(inMemoryDatabasePath),
        sqfliteFactory: databaseFactoryFfi,
      ),
    );
    client.homeserver = Uri.parse('https://matrix.metal.men');
  });

  tearDown(() => client.dispose(closeDatabase: true));

  final invalidMxc = throwsA(
    isA<Exception>().having(
      (e) => e.toString(),
      'message',
      contains('Invalid MXC URI: No host specified'),
    ),
  );

  // The guard fires when the download address the SDK resolves has no host.
  // That is what happens for a value that is not an mxc:// URI at all.
  test('CFG-20 an empty URI throws and sends no request', () async {
    await expectLater(client.downloadMxcCached(Uri()), invalidMxc);
    expect(requests, isEmpty);
  });

  test('CFG-20 a non-mxc URI throws and sends no request', () async {
    await expectLater(
      client.downloadMxcCached(Uri.parse('https://metal.men/avatar.png')),
      invalidMxc,
    );
    expect(requests, isEmpty);
  });

  test('CFG-20 the same holds for a thumbnail', () async {
    await expectLater(
      client.downloadMxcCached(Uri(), isThumbnail: true, width: 64, height: 64),
      invalidMxc,
    );
    expect(requests, isEmpty);
  });

  test('a well-formed mxc URI is downloaded from the homeserver', () async {
    await client.downloadMxcCached(Uri.parse('mxc://metal.men/abc'));

    expect(
      requests.last,
      Uri.parse(
        'https://matrix.metal.men/_matrix/media/v3/download/metal.men/abc',
      ),
    );
  });
}
