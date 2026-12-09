// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Characterization tests for the member API (lib/services/metal_api.dart) and
// its cached model (lib/models/metal_member.dart). Row ids refer to
// docs/testing/metal-test-map.md.
//
// The member is test/fixtures/metal_member.json: invented data. Hive writes to
// a temp directory. No request leaves the machine.
//
// The API token is never printed: assertions on the Authorization header only
// compare booleans and lengths, so a failure cannot echo it.

// hive and shared_preferences come in through hive_flutter / fluffychat.
// ignore_for_file: depend_on_referenced_packages

import 'dart:convert';
import 'dart:io';

import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/metal/models/metal_member.dart';
import 'package:fluffychat/metal/services/metal_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Records what an adapter writes, in order.
class _RecordingWriter implements BinaryWriter {
  final values = <dynamic>[];

  @override
  void write<T>(T value, {bool writeTypeId = true}) => values.add(value);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Hands an adapter the given values, in order.
class _QueueReader implements BinaryReader {
  _QueueReader(List<dynamic> values) : _values = List.of(values);

  final List<dynamic> _values;

  @override
  dynamic read([int? typeId]) => _values.removeAt(0);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final fixtureText = File(
    'test/fixtures/metal_member.json',
  ).readAsStringSync();
  final fixture = json.decode(fixtureText) as Map<String, dynamic>;

  late Directory tempDir;
  late List<http.Request> requests;

  /// Runs [body] with every HTTP request answered by [handler] (default: the
  /// fixture with a 200) and recorded in [requests].
  Future<T> withApi<T>(
    Future<T> Function() body, {
    http.Response Function(http.Request request)? handler,
  }) => http.runWithClient(
    body,
    () => MockClient((request) async {
      requests.add(request);
      return handler?.call(request) ?? http.Response(fixtureText, 200);
    }),
  );

  /// What the member box holds on disk right now.
  Future<Map<dynamic, MetalMember>> boxContents() async {
    final box = await Hive.openBox<MetalMember>(AppConfig.metalMembersHiveBox);
    final contents = box.toMap();
    await box.close();
    return contents;
  }

  setUpAll(() {
    // What main.dart does after Hive.initFlutter().
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(MetalMemberAdapter());
    }
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('metal_api_test');
    Hive.init(tempDir.path);
    SharedPreferences.setMockInitialValues({});
    requests = [];
  });

  tearDown(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  group('fetchMetalMemberProfile', () {
    test('HOME-6 requests {metalApiUrl}/matrix/profile/<id>', () async {
      await withApi(() => MetalApi().fetchMetalMemberProfile('jdoe'));

      expect(requests, hasLength(1));
      expect(requests.single.method, 'GET');
      expect(
        requests.single.url.toString(),
        '${AppConfig.metalApiUrl}/matrix/profile/jdoe',
      );
      expect(
        requests.single.url.toString(),
        'https://us-central1-metal-men-8caa8.cloudfunctions.net/api'
        '/matrix/profile/jdoe',
      );
    });

    test('HOME-6 sends a Bearer token', () async {
      await withApi(() => MetalApi().fetchMetalMemberProfile('jdoe'));

      final authorization = requests.single.headers['Authorization'] ?? '';
      expect(authorization.startsWith('Bearer '), isTrue);
      expect(authorization.length, greaterThan(7));
    });

    test('HOME-6 parses the response into a MetalMember', () async {
      final member = await withApi(
        () => MetalApi().fetchMetalMemberProfile('jdoe'),
      );

      expect(member.email, fixture['email']);
      expect(member.city, fixture['city']);
      expect(member.roles, fixture['roles']);
      expect(member.email, 'jdoe@example.com');
      expect(member.phone, '+1 555 0100');
      expect(member.shortBio, 'Invented member used only in tests.');
      expect(member.interest, 'Sailing, woodworking');
      expect(member.linkedin, 'https://www.linkedin.com/in/jdoe-example');
      expect(member.city, 'Springfield');
      expect(member.state, 'Oregon');
      expect(member.country, 'United States');
      expect(member.roles, ['Member', 'Group Leader']);
    });

    test('HOME-6 a second call is served from the Hive box', () async {
      final first = await withApi(
        () => MetalApi().fetchMetalMemberProfile('jdoe'),
      );
      expect(requests, hasLength(1));

      // The service closes the box after every call, so this one is read back
      // from disk through MetalMemberAdapter.
      final second = await withApi(
        () => MetalApi().fetchMetalMemberProfile('jdoe'),
        handler: (request) => http.Response('must not be asked', 500),
      );

      expect(requests, hasLength(1), reason: 'no second HTTP request');
      expect(second.toJson(), first.toJson());
      expect(second.toJson(), fixture);
    });

    test('HOME-6 the cache is per id: another id asks the server', () async {
      await withApi(() => MetalApi().fetchMetalMemberProfile('jdoe'));
      await withApi(() => MetalApi().fetchMetalMemberProfile('asmith'));

      expect(requests.map((r) => r.url.path.split('/').last), [
        'jdoe',
        'asmith',
      ]);
      expect((await boxContents()).keys, unorderedEquals(['jdoe', 'asmith']));
    });

    test('HOME-7 a non-200 throws and caches nothing', () async {
      await expectLater(
        withApi(
          () => MetalApi().fetchMetalMemberProfile('jdoe'),
          handler: (request) => http.Response('{"error":"nope"}', 404),
        ),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            'Exception: Failed to fetch metal member profile',
          ),
        ),
      );

      expect(await boxContents(), isEmpty);

      // The next call asks again.
      await withApi(() => MetalApi().fetchMetalMemberProfile('jdoe'));
      expect(requests, hasLength(2));
    });
  });

  group('getResetPasswordLink', () {
    test('HOME-6 requests {metalApiUrl}/matrix/reset-password/<id> and '
        'returns the body as is', () async {
      final link = await withApi(
        () => MetalApi().getResetPasswordLink('jdoe'),
        handler: (request) =>
            http.Response('https://example.com/reset?ticket=abc', 200),
      );

      expect(requests, hasLength(1));
      expect(requests.single.method, 'GET');
      expect(
        requests.single.url.toString(),
        '${AppConfig.metalApiUrl}/matrix/reset-password/jdoe',
      );
      final authorization = requests.single.headers['Authorization'] ?? '';
      expect(authorization.startsWith('Bearer '), isTrue);
      expect(authorization.length, greaterThan(7));
      expect(link, 'https://example.com/reset?ticket=abc');
    });

    test('HOME-6 the reset link is never cached', () async {
      await withApi(
        () => MetalApi().getResetPasswordLink('jdoe'),
        handler: (request) => http.Response('one', 200),
      );
      final second = await withApi(
        () => MetalApi().getResetPasswordLink('jdoe'),
        handler: (request) => http.Response('two', 200),
      );

      expect(requests, hasLength(2));
      expect(second, 'two');
    });

    test('HOME-7 a non-200 throws', () async {
      await expectLater(
        withApi(
          () => MetalApi().getResetPasswordLink('jdoe'),
          handler: (request) => http.Response('', 500),
        ),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            'Exception: Failed to fetch password reset link',
          ),
        ),
      );
    });
  });

  group('cache rules', () {
    const hour = 60 * 60 * 1000;

    test('HOME-7 the timestamp key is lastCacheTime, the box metalMembers', () {
      expect(MetalApi.cacheTimeKey, 'lastCacheTime');
      expect(AppConfig.metalMembersHiveBox, 'metalMembers');
    });

    test('HOME-7 isCacheValid is false with no timestamp', () async {
      expect(await MetalApi.isCacheValid(), isFalse);
    });

    test('HOME-7 isCacheValid is true inside the hour', () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      SharedPreferences.setMockInitialValues({
        'lastCacheTime': now - (hour - 60 * 1000),
      });

      expect(await MetalApi.isCacheValid(), isTrue);
    });

    test('HOME-7 isCacheValid is false after one hour', () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      SharedPreferences.setMockInitialValues({'lastCacheTime': now - hour});

      expect(await MetalApi.isCacheValid(), isFalse);
    });

    test('HOME-6 clearCache empties the box', () async {
      await withApi(() => MetalApi().fetchMetalMemberProfile('jdoe'));
      expect((await boxContents()).keys, ['jdoe']);

      await MetalApi.clearCache();

      expect(await boxContents(), isEmpty);

      // So the next call asks the server again.
      await withApi(() => MetalApi().fetchMetalMemberProfile('jdoe'));
      expect(requests, hasLength(2));
    });

    test('HOME-7 clearCache stamps the time, which makes the cache valid '
        'for the next hour', () async {
      expect(await MetalApi.isCacheValid(), isFalse);
      final before = DateTime.now().millisecondsSinceEpoch;

      await MetalApi.clearCache();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('lastCacheTime'), greaterThanOrEqualTo(before));
      expect(await MetalApi.isCacheValid(), isTrue);
    });

    test('HOME-7 what main.dart does at start: a stale cache is dropped, a '
        'fresh one is kept', () async {
      // main.dart: if (!await MetalApi.isCacheValid()) MetalApi.clearCache();
      Future<void> appStart() async {
        if (!await MetalApi.isCacheValid()) await MetalApi.clearCache();
      }

      await withApi(() => MetalApi().fetchMetalMemberProfile('jdoe'));

      // First start: no timestamp yet, so the cache is dropped.
      await appStart();
      expect(await boxContents(), isEmpty);

      // A profile cached now survives a start inside the hour...
      await withApi(() => MetalApi().fetchMetalMemberProfile('jdoe'));
      await appStart();
      expect((await boxContents()).keys, ['jdoe']);

      // ...and is dropped by a start after it.
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(
        'lastCacheTime',
        DateTime.now().millisecondsSinceEpoch - hour,
      );
      await appStart();
      expect(await boxContents(), isEmpty);
    });
  });

  group('MetalMember', () {
    test('HOME-8 optional fields default to empty', () {
      final member = MetalMember(email: 'jdoe@example.com');

      expect(member.email, 'jdoe@example.com');
      expect(member.phone, '');
      expect(member.shortBio, '');
      expect(member.interest, '');
      expect(member.linkedin, '');
      expect(member.city, '');
      expect(member.state, '');
      expect(member.country, '');
      expect(member.roles, isEmpty);
    });

    test('HOME-8 fromJson: missing or null optional fields become empty', () {
      final member = MetalMember.fromJson({
        'email': 'jdoe@example.com',
        'phone': null,
        'city': null,
        'roles': <dynamic>[],
      });

      expect(member.toJson(), {
        'email': 'jdoe@example.com',
        'phone': '',
        'shortBio': '',
        'interest': '',
        'linkedin': '',
        'city': '',
        'state': '',
        'country': '',
        'roles': <String>[],
      });
    });

    test('HOME-8 toJson gives back what fromJson was given', () {
      expect(MetalMember.fromJson(fixture).toJson(), fixture);
    });

    // One distinct value per field, so a swap cannot go unnoticed.
    MetalMember distinctMember() => MetalMember(
      email: 'email-value',
      phone: 'phone-value',
      shortBio: 'shortBio-value',
      interest: 'interest-value',
      linkedin: 'linkedin-value',
      city: 'city-value',
      state: 'state-value',
      country: 'country-value',
      roles: ['role-one', 'role-two'],
    );

    const wireOrder = <dynamic>[
      'email-value',
      'phone-value',
      'shortBio-value',
      'interest-value',
      'linkedin-value',
      'city-value',
      'state-value',
      'country-value',
      ['role-one', 'role-two'],
    ];

    test('HOME-8 the adapter has type id 0', () {
      expect(MetalMemberAdapter().typeId, 0);
    });

    test('HOME-8 the adapter writes the fields in a fixed order', () {
      final writer = _RecordingWriter();

      MetalMemberAdapter().write(writer, distinctMember());

      expect(writer.values, wireOrder);
    });

    test('HOME-8 the adapter reads the fields in the same order', () {
      final member = MetalMemberAdapter().read(_QueueReader(wireOrder));

      expect(member.toJson(), distinctMember().toJson());
    });

    test('HOME-8 survives a Hive write and read from disk', () async {
      var box = await Hive.openBox<MetalMember>(AppConfig.metalMembersHiveBox);
      await box.put('distinct', distinctMember());
      await box.put('defaults', MetalMember(email: 'only@example.com'));
      await box.close();

      box = await Hive.openBox<MetalMember>(AppConfig.metalMembersHiveBox);
      final distinct = box.get('distinct')!;
      final defaults = box.get('defaults')!;
      await box.close();

      expect(distinct.toJson(), distinctMember().toJson());
      expect(
        defaults.toJson(),
        MetalMember(email: 'only@example.com').toJson(),
      );
    });
  });
}
