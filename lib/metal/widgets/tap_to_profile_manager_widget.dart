// SPDX-FileCopyrightText: 2025-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/metal/widgets/tap_to_open_link_widget.dart';
import 'package:fluffychat/utils/url_launcher.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class TapToProfileManagerWidget extends StatelessWidget {
  const TapToProfileManagerWidget({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    const url = AppConfig.metalConnectProfileManagerUrl;
    return TapToOpenLinkWidget(
      url: url,
      onTap: () {
        if (kIsWeb) {
          UrlLauncher(context, url).launchUrl();
        } else {
          context.go(
            Uri(
              path: '/metal-connect/webview',
              queryParameters: {'url': url, 'title': 'Profile Manager'},
            ).toString(),
          );
        }
      },
      child: child,
    );
  }
}
