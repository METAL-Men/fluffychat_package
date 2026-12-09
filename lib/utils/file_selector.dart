// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:file_picker/file_picker.dart';
import 'package:file_selector/file_selector.dart';
import 'package:fluffychat/utils/platform_infos.dart'; // METAL
import 'package:fluffychat/widgets/app_lock.dart';
import 'package:fluffychat/widgets/future_loading_dialog.dart';
import 'package:flutter/widgets.dart';

// METAL: extensions to fall back to when working around the FileType.image
// bug below. Kept broad to match what file_picker's own image/* filter accepts.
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

// METAL: test hook. PlatformInfos.isAndroid reads dart:io, so a test on the
// VM cannot reach the Android workaround in selectFiles any other way.
@visibleForTesting
bool? debugSelectFilesIsAndroid;

Future<List<XFile>> selectFiles(
  BuildContext context, {
  String? title,
  FileType type = FileType.any,
  bool allowMultiple = false,
}) async {
  // METAL: workaround. file_picker's native Android FileType.image path builds
  // its picker intent using the external storage directory as the data URI,
  // which makes resolveActivity() fail on some devices/ROMs and silently
  // returns no files (no error, no crash). FileType.custom with explicit
  // extensions takes the ACTION_OPEN_DOCUMENT path instead, which doesn't
  // hit this bug.
  final isAndroidImagePick =
      (debugSelectFilesIsAndroid ?? PlatformInfos.isAndroid) &&
      type == FileType.image;

  final result = await AppLock.of(context).pauseWhile(
    showFutureLoadingDialog(
      context: context,
      future: () async {
        if (allowMultiple) {
          final result = await FilePicker.pickFiles(
            // METAL: the Android workaround above.
            type: isAndroidImagePick ? FileType.custom : type,
            allowedExtensions: isAndroidImagePick ? _imageExtensions : null,
            dialogTitle: title,
          );
          return result.map((file) => file.xFile).toList();
        }
        final result = await FilePicker.pickFile(
          // METAL: the Android workaround above.
          type: isAndroidImagePick ? FileType.custom : type,
          allowedExtensions: isAndroidImagePick ? _imageExtensions : null,
          dialogTitle: title,
        );
        return [?result?.xFile];
      },
    ),
  );
  return result.result ?? [];
}
