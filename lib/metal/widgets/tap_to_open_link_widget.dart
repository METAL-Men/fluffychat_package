// SPDX-FileCopyrightText: 2025-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/utils/url_launcher.dart';
import 'package:material_ui/material_ui.dart';

class TapToOpenLinkWidget extends StatelessWidget {
  const TapToOpenLinkWidget({
    super.key,
    required this.url,
    required this.child,
    this.onTap,
  });

  final String url;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap:
            onTap ??
            () async {
              UrlLauncher(context, url).launchUrl();
            },
        child: child,
      ),
    );
  }
}
