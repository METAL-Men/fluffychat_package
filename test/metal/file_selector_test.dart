// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

// Tests for METAL's Android workaround in the file picker
// (lib/utils/file_selector.dart): on Android, an image pick (a chat or group
// avatar) is asked of file_picker as FileType.custom with a list of image
// extensions, because its FileType.image path returns nothing on some devices.
//
// `PlatformInfos.isAndroid` reads dart:io, so the tests say which platform it
// is through `debugSelectFilesIsAndroid`. file_picker is answered by a fake
// platform that records what it was asked.

import 'package:file_picker/file_picker.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/utils/file_selector.dart';
import 'package:fluffychat/widgets/app_lock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_matrix.dart';

const _imageExtensions = [
  'jpg',
  'jpeg',
  'png',
  'gif',
  'bmp',
  'webp',
  'heic',
  'heif',
];

/// One `pickFile` or `pickFiles` call the fake platform got. file_picker 13
/// has one method for a single file and one for several; `allowMultiple`
/// records which of the two was called.
typedef _Pick = ({
  FileType type,
  List<String>? allowedExtensions,
  int compressionQuality,
  bool allowMultiple,
  String? dialogTitle,
});

class _FakeFilePicker extends FilePickerPlatform {
  final picks = <_Pick>[];

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    picks.add((
      type: type,
      allowedExtensions: allowedExtensions,
      compressionQuality: compressionQuality,
      allowMultiple: false,
      dialogTitle: dialogTitle,
    ));
    // As when the member closes the picker without choosing.
    return null;
  }

  @override
  Future<List<PlatformFile>> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    picks.add((
      type: type,
      allowedExtensions: allowedExtensions,
      compressionQuality: compressionQuality,
      allowMultiple: true,
      dialogTitle: dialogTitle,
    ));
    // As when the member closes the picker without choosing.
    return [];
  }
}

/// Runs `selectFiles` from a page below `AppLock`, as the app does, on
/// Android or not, and returns what file_picker was asked.
Future<_Pick> _select(
  WidgetTester tester, {
  required bool android,
  required FileType type,
  bool allowMultiple = false,
}) async {
  final picker = _FakeFilePicker();
  final previous = FilePickerPlatform.instance;
  FilePickerPlatform.instance = picker;
  addTearDown(() => FilePickerPlatform.instance = previous);
  debugSelectFilesIsAndroid = android;
  addTearDown(() => debugSelectFilesIsAndroid = null);

  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: L10n.localizationsDelegates,
      supportedLocales: L10n.supportedLocales,
      home: AppLockWidget(
        pincode: null,
        useBiometrics: false,
        isLoggedIn: true,
        child: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => selectFiles(
                context,
                title: 'Choose',
                type: type,
                allowMultiple: allowMultiple,
              ),
              child: const Text('pick'),
            ),
          ),
        ),
      ),
    ),
  );
  await pumpL10n(tester);
  await tester.tap(find.text('pick'));
  await tester.pumpAndSettle();

  expect(picker.picks, hasLength(1));
  return picker.picks.single;
}

void main() {
  group('picking a file on Android', () {
    testWidgets('asks for an image as custom files with the image '
        'extensions', (tester) async {
      final pick = await _select(tester, android: true, type: FileType.image);

      expect(pick.type, FileType.custom);
      expect(pick.allowedExtensions, _imageExtensions);
      expect(pick.compressionQuality, 0);
      expect(pick.allowMultiple, isFalse);
      expect(pick.dialogTitle, 'Choose');
    });

    testWidgets('does the same when several images may be chosen', (
      tester,
    ) async {
      final pick = await _select(
        tester,
        android: true,
        type: FileType.image,
        allowMultiple: true,
      );

      expect(pick.type, FileType.custom);
      expect(pick.allowedExtensions, _imageExtensions);
      expect(pick.compressionQuality, 0);
      expect(pick.allowMultiple, isTrue);
    });

    testWidgets('leaves any other kind of file as it was asked for', (
      tester,
    ) async {
      final any = await _select(tester, android: true, type: FileType.any);
      expect(any.type, FileType.any);
      expect(any.allowedExtensions, isNull);

      final video = await _select(tester, android: true, type: FileType.video);
      expect(video.type, FileType.video);
      expect(video.allowedExtensions, isNull);
    });
  });

  group('picking a file on other platforms', () {
    testWidgets('asks for an image as an image', (tester) async {
      final pick = await _select(tester, android: false, type: FileType.image);

      expect(pick.type, FileType.image);
      expect(pick.allowedExtensions, isNull);
      expect(pick.compressionQuality, 0);
    });
  });
}
