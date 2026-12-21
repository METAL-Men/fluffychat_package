// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async'; // METAL

import 'package:cross_file/cross_file.dart';
import 'package:fluffychat/utils/platform_infos.dart';
import 'package:light_compressor_v2/light_compressor_v2.dart';
import 'package:matrix/matrix.dart';
import 'package:mime/mime.dart';

extension ResizeImage on XFile {
  // METAL: compression can hang indefinitely on some devices for large
  // gallery-sourced videos (camera-captured clips are capped much smaller),
  // which used to leave the send dialog looking permanently frozen. Bail out
  // and fall back to the uncompressed file instead of waiting forever.
  static const Duration _compressionTimeout = Duration(seconds: 90);

  Future<MatrixVideoFile> getVideoInfo({bool compress = true}) async {
    MediaInfo? mediaInfo;
    String? destinationPath;
    try {
      if (PlatformInfos.isMobile || PlatformInfos.isMacOS) {
        if (compress) {
          // METAL: with a timeout (see _compressionTimeout).
          final result = await LightCompressor()
              .compressVideo(
                path: path,
                videoQuality: VideoQuality.medium,
                android: AndroidConfig(isSharedStorage: false),
                ios: IOSConfig(saveInGallery: false),
                video: Video(videoName: name, targetSizeMb: 5),
                // METAL: keep compressing if the member leaves the app or the
                // screen locks. On Android this runs the library's data sync
                // foreground service (declared in Play Console) with a progress
                // notification and a Cancel action; iOS ignores it.
                background: const BackgroundConfig(
                  notificationTitle: 'Compressing video',
                ),
              )
              .timeout(_compressionTimeout);
          if (result is OnFailure) {
            Logs().e('Failed to compress video!', result);
          }
          if (result is OnSuccess) {
            destinationPath = result.destinationPath;
          }
        }
        // METAL: with a timeout (see _compressionTimeout).
        mediaInfo = await LightCompressor()
            .getMediaInfo(destinationPath ?? path)
            .timeout(_compressionTimeout);
      }
    } catch (e, s) {
      Logs().w('Error while fetching video media info', e, s);
      // METAL: stop a compression that timed out.
      if (compress) {
        unawaited(LightCompressor().cancelCompression());
      }
    }

    return MatrixVideoFile(
      bytes: destinationPath != null
          ? await XFile(destinationPath).readAsBytes()
          : await readAsBytes(),
      name: name,
      mimeType: destinationPath != null
          ? lookupMimeType(destinationPath)
          : mimeType,
      width: mediaInfo?.width,
      height: mediaInfo?.height,
      duration: mediaInfo?.duration?.inMilliseconds,
    );
  }

  Future<MatrixImageFile?> getVideoThumbnail() async {
    if (!PlatformInfos.isMobile) return null;

    try {
      // METAL: with a timeout (see _compressionTimeout).
      final thumbnailPath = await LightCompressor()
          .getVideoThumbnail(path)
          .timeout(_compressionTimeout);
      final bytes = await XFile(thumbnailPath).readAsBytes();
      return MatrixImageFile(bytes: bytes, name: name);
    } catch (e, s) {
      Logs().w('Error while compressing video', e, s);
    }
    return null;
  }
}
