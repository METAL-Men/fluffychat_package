// SPDX-FileCopyrightText: 2025-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:package_info_plus/package_info_plus.dart';

abstract class MetalPlatformInfos {
  static Future<String> getVersionAndBuild() async {
    try {
      final result = await PackageInfo.fromPlatform();
      final versionAndBuild = '${result.version}(${result.buildNumber})';

      return versionAndBuild;
    } catch (e) {
      return 'Not Available';
    }
  }
}
