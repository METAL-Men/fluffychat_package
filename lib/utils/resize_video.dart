// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async'; // METAL

import 'package:cross_file/cross_file.dart';
import 'package:fluffychat/utils/platform_infos.dart';
import 'package:matrix/matrix.dart';
import 'package:video_compress/video_compress.dart';

extension ResizeImage on XFile {
  static const int max = 1200;
  static const int quality = 40;

  // METAL: compression can hang indefinitely on some devices for large
  // gallery-sourced videos (camera-captured clips are capped much smaller),
  // which used to leave the send dialog looking permanently frozen. Bail out
  // and fall back to the uncompressed file instead of waiting forever.
  static const Duration _compressionTimeout = Duration(seconds: 90);

  Future<MatrixVideoFile> getVideoInfo({bool compress = true}) async {
    MediaInfo? mediaInfo;
    try {
      if (PlatformInfos.isMobile) {
        // will throw an error e.g. on Android SDK < 18
        // METAL: with a timeout (see _compressionTimeout).
        mediaInfo =
            await (compress
                    ? VideoCompress.compressVideo(path, deleteOrigin: true)
                    : VideoCompress.getMediaInfo(path))
                .timeout(_compressionTimeout);
      }
    } catch (e, s) {
      Logs().w('Error while fetching video media info', e, s);
      // METAL: stop a compression that timed out.
      if (compress) {
        unawaited(VideoCompress.cancelCompression());
      }
    }

    return MatrixVideoFile(
      bytes: (await mediaInfo?.file?.readAsBytes()) ?? await readAsBytes(),
      name: name,
      mimeType: mimeType,
      // on Android width and height is reversed:
      // https://github.com/jonataslaw/VideoCompress/issues/172
      width: PlatformInfos.isAndroid ? mediaInfo?.height : mediaInfo?.width,
      height: PlatformInfos.isAndroid ? mediaInfo?.width : mediaInfo?.height,
      duration: mediaInfo?.duration?.round(),
    );
  }

  Future<MatrixImageFile?> getVideoThumbnail() async {
    if (!PlatformInfos.isMobile) return null;

    try {
      // METAL: with a timeout (see _compressionTimeout).
      final bytes = await VideoCompress.getByteThumbnail(
        path,
      ).timeout(_compressionTimeout);
      if (bytes == null) return null;
      return MatrixImageFile(bytes: bytes, name: name);
    } catch (e, s) {
      Logs().w('Error while compressing video', e, s);
    }
    return null;
  }
}
