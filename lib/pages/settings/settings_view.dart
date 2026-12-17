// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:async/async.dart';
// METAL: app_config and themes instead of setting_keys (privacy link, About
// switch, column mode).
import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/config/themes.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/metal/widgets/app_version.dart'; // METAL
import 'package:fluffychat/metal/widgets/powered_by_apexive_widget.dart'; // METAL
import 'package:fluffychat/metal/widgets/tap_to_profile_manager_widget.dart'; // METAL
import 'package:fluffychat/pages/chat_list/navigation_rail.dart'; // METAL
// METAL: no import of utils/fluffy_share.dart (the Matrix id is not shared).
import 'package:fluffychat/utils/platform_infos.dart';
import 'package:fluffychat/widgets/avatar.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart' hide Result;
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';

// METAL: no import of widgets/mxc_image_viewer.dart (the avatar opens the
// Profile Manager).
import 'settings.dart';

class SettingsView extends StatelessWidget {
  final SettingsController controller;

  const SettingsView(this.controller, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeRoute = GoRouter.of(
      context,
    ).routeInformationProvider.value.uri.path;

    // METAL: the page is a local so that the navigation rail can sit beside it
    // in column mode (see the end of this method).
    final page = Scaffold(
      appBar: AppBar(
        title: Text(L10n.of(context).settings),
        leading: Center(
          // METAL: a close button, not a back button.
          child: CloseButton(onPressed: () => context.go('/rooms')),
        ),
        // METAL: Logout is in the app bar, not at the end of the list.
        actions: [
          TextButton.icon(
            onPressed: controller.logoutAction,
            label: Text(L10n.of(context).logout),
            icon: const Icon(Icons.logout_outlined),
          ),
        ],
      ),
      body: ListTileTheme(
        iconColor: theme.colorScheme.onSurface,
        child: ListView(
          key: const Key('SettingsListViewContent'),
          children: <Widget>[
            FutureBuilder<Profile>(
              future: controller.profileFuture,
              builder: (context, snapshot) {
                final profile = snapshot.data;
                final avatar = profile?.avatarUrl;
                final mxid =
                    Matrix.of(context).client.userID ?? L10n.of(context).user;
                final displayname =
                    profile?.displayName ?? mxid.localpart ?? mxid;
                // METAL: METAL's header (avatar left, name and id beside it).
                // Upstream v2.11.6 centres the header and adds an avatar
                // menu; the avatar and name cannot be changed here, so its
                // avatarActions / avatarButtonStyle locals are left out.
                return Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Stack(
                        children: [
                          // METAL: the avatar opens the Profile Manager. It
                          // cannot be viewed full-screen or changed here.
                          TapToProfileManagerWidget(
                            child: Material(
                              elevation:
                                  theme.appBarTheme.scrolledUnderElevation ?? 4,
                              shadowColor: theme.appBarTheme.shadowColor,
                              shape: RoundedRectangleBorder(
                                side: BorderSide(color: theme.dividerColor),
                                borderRadius: BorderRadius.circular(
                                  Avatar.defaultSize * 2.5,
                                ),
                              ),
                              child: Avatar(
                                mxContent: avatar,
                                name: displayname,
                                size: Avatar.defaultSize * 2.5,
                              ),
                            ),
                          ),
                          /*
                          if (profile != null)
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: FloatingActionButton.small(
                                elevation: 2,
                                onPressed: controller.setAvatarAction,
                                heroTag: null,
                                child: const Icon(Icons.camera_alt_outlined),
                              ),
                            ),
                          */
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: .center,
                        crossAxisAlignment: .start,
                        children: [
                          TextButton.icon(
                            // METAL: the name cannot be changed here.
                            onPressed: () {},
                            style: TextButton.styleFrom(
                              foregroundColor: theme.colorScheme.onSurface,
                              iconColor: theme.colorScheme.onSurface,
                            ),
                            label: Text(
                              displayname,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              // METAL: default text size.
                              // style: const TextStyle(fontSize: 18),
                            ),
                          ),
                          TextButton.icon(
                            // METAL: the Matrix id is not copied or shared.
                            onPressed: () {},
                            style: TextButton.styleFrom(
                              foregroundColor: theme.colorScheme.secondary,
                              iconColor: theme.colorScheme.secondary,
                            ),
                            label: Text(
                              mxid,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              //    style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
            // METAL: no chat backup switch (encryption is off). Upstream
            // v2.11.6 has it here, above "manage account".
            FutureBuilder(
              future: Result.capture(
                Matrix.of(context).client.getAuthMetadata(),
              ).then((result) => result.asValue?.value),
              builder: (context, snapshot) {
                final accountManageUrl = snapshot.data?.accountManagementUri;
                if (accountManageUrl == null) {
                  return const SizedBox.shrink();
                }
                return ListTile(
                  leading: const Icon(Icons.account_circle_outlined),
                  title: Text(L10n.of(context).manageAccount),
                  trailing: const Icon(Icons.open_in_new_outlined),
                  onTap: () => launchUrl(
                    accountManageUrl,
                    mode: LaunchMode.inAppBrowserView,
                  ),
                );
              },
            ),
            // METAL: thin dividers.
            Divider(height: 1, color: theme.dividerColor),
            Divider(height: 1, color: theme.dividerColor), // METAL
            ListTile(
              leading: const Icon(Icons.format_paint_outlined),
              title: Text(L10n.of(context).changeTheme),
              tileColor: activeRoute.startsWith('/rooms/settings/style')
                  ? theme.colorScheme.surfaceContainerHigh
                  : null,
              onTap: () => context.go('/rooms/settings/style'),
              trailing: const Icon(Icons.chevron_right_outlined), // METAL
            ),
            // METAL: the member's METAL profile.
            ListTile(
              leading: const Icon(Icons.person_outlined),
              title: const Text('Profile'),
              tileColor: activeRoute.startsWith('/rooms/settings/profile')
                  ? theme.colorScheme.surfaceContainerHigh
                  : null,
              onTap: () => context.go('/rooms/settings/profile'),
              trailing: const Icon(Icons.chevron_right_outlined),
            ),
            ListTile(
              leading: const Icon(Icons.notifications_outlined),
              title: Text(L10n.of(context).notifications),
              tileColor: activeRoute.startsWith('/rooms/settings/notifications')
                  ? theme.colorScheme.surfaceContainerHigh
                  : null,
              onTap: () => context.go('/rooms/settings/notifications'),
              trailing: const Icon(Icons.chevron_right_outlined), // METAL
            ),
            ListTile(
              leading: const Icon(Icons.devices_outlined),
              title: Text(L10n.of(context).devices),
              onTap: () => context.go('/rooms/settings/devices'),
              tileColor: activeRoute.startsWith('/rooms/settings/devices')
                  ? theme.colorScheme.surfaceContainerHigh
                  : null,
              trailing: const Icon(Icons.chevron_right_outlined), // METAL
            ),
            ListTile(
              leading: const Icon(Icons.forum_outlined),
              title: Text(L10n.of(context).chat),
              onTap: () => context.go('/rooms/settings/chat'),
              tileColor: activeRoute.startsWith('/rooms/settings/chat')
                  ? theme.colorScheme.surfaceContainerHigh
                  : null,
              trailing: const Icon(Icons.chevron_right_outlined), // METAL
            ),
            ListTile(
              leading: const Icon(Icons.shield_outlined),
              title: Text(L10n.of(context).security),
              onTap: () => context.go('/rooms/settings/security'),
              tileColor: activeRoute.startsWith('/rooms/settings/security')
                  ? theme.colorScheme.surfaceContainerHigh
                  : null,
              trailing: const Icon(Icons.chevron_right_outlined), // METAL
            ),
            Divider(height: 1, color: theme.dividerColor), // METAL
            // METAL: no homeserver entry.
            /*
            ListTile(
              leading: const Icon(Icons.dns_outlined),
              title: Text(
                L10n.of(context).aboutHomeserver(
                  Matrix.of(context).client.userID?.domain ?? 'homeserver',
                ),
              ),
              onTap: () => context.go('/rooms/settings/homeserver'),
              tileColor: activeRoute.startsWith('/rooms/settings/homeserver')
                  ? theme.colorScheme.surfaceContainerHigh
                  : null,
            ),
            */
            // METAL: Help opens the METAL Connect help page.
            ListTile(
              leading: const Icon(Icons.help_outline_outlined),
              title: Text(L10n.of(context).help),
              onTap: () => launchUrlString(AppConfig.supportUrl),
              trailing: const Icon(Icons.open_in_new_outlined),
            ),
            ListTile(
              // METAL: METAL's privacy policy, with METAL's icon.
              leading: const Icon(Icons.shield_sharp),
              title: Text(L10n.of(context).privacy),
              onTap: () => launchUrlString(AppConfig.privacyUrl),
              trailing: const Icon(Icons.open_in_new_outlined),
            ),
            // METAL: About only when AppConfig.showAbout is on (it is off).
            if (AppConfig.showAbout)
              ListTile(
                leading: const Icon(Icons.info_outline_rounded),
                title: Text(L10n.of(context).about),
                onTap: () => PlatformInfos.showDialog(context),
                trailing: const Icon(Icons.chevron_right_outlined),
              ),
            // METAL: Logout is in the app bar. The list ends with the Apexive
            // credit and the app version.
            /*
            Divider(color: theme.dividerColor),
            ListTile(
              leading: const Icon(Icons.logout_outlined),
              title: Text(L10n.of(context).logout),
              onTap: controller.logoutAction,
            ),
            */
            const PoweredByApexiveWidget(),
            const SizedBox(height: 8),
            const AppVersion(),
            const SizedBox(height: 36),
          ],
        ),
      ),
    );
    // METAL: in column mode the navigation rail stays beside the settings.
    return Row(
      children: [
        if (FluffyThemes.isColumnMode(context)) ...[
          SpacesNavigationRail(
            activeSpaceId: null,
            onGoToChats: () => context.go('/rooms'),
            onGoToSpaceId: (spaceId) => context.go('/rooms?spaceId=$spaceId'),
          ),
          Container(color: theme.dividerColor, width: 1),
        ],
        Expanded(child: page),
      ],
    );
  }
}
