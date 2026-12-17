// SPDX-FileCopyrightText: 2025-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/metal/utils/metal_platform_infos.dart';
import 'package:material_ui/material_ui.dart';

class AppVersion extends StatefulWidget {
  const AppVersion({super.key});

  @override
  State<AppVersion> createState() => _AppVersionState();
}

class _AppVersionState extends State<AppVersion> {
  late Future<String> appVersionFuture;
  @override
  void initState() {
    super.initState();

    appVersionFuture = MetalPlatformInfos.getVersionAndBuild();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FutureBuilder(
      future: appVersionFuture,
      builder: (context, snapshot) {
        final appVersion = snapshot.data;
        if (appVersion == null) {
          return const SizedBox();
        }

        final effectiveAppVersion = appVersion.replaceFirst('-metal', '');

        return Text(
          'version $effectiveAppVersion',
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        );
      },
    );
  }
}
