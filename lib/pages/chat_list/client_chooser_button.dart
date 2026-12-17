// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:async/async.dart';
import 'package:fluffychat/config/app_config.dart'; // METAL
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/widgets/avatar.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:flutter/scheduler.dart'; // METAL
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart' hide Result;

import '../../utils/fluffy_share.dart';
import 'chat_list.dart';

// METAL: stateful. The menu is opened with showMenu from a tap handler, and
// its entries are built from the Matrix state and text theme saved while the
// button is mounted, so nothing is looked up through a context that may be
// gone by the time the menu closes.
class ClientChooserButton extends StatefulWidget {
  final ChatListController controller;

  const ClientChooserButton(this.controller, {super.key});

  @override
  State<ClientChooserButton> createState() => _ClientChooserButtonState();
}

class _ClientChooserButtonState extends State<ClientChooserButton> {
  TextTheme? _savedTextTheme;
  MatrixState? _savedMatrix;

  final GlobalKey _buttonKey = GlobalKey();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _savedTextTheme = Theme.of(context).textTheme;
    _savedMatrix = Matrix.of(context);
  }

  List<PopupMenuEntry<Object>> _bundleMenuItems(BuildContext context) {
    // METAL: saved in didChangeDependencies, so never null here.
    final matrix = _savedMatrix!;
    final bundles = matrix.accountBundles.keys.toList()
      ..sort(
        (a, b) => a!.isValidMatrixIdStrict() == b!.isValidMatrixIdStrict()
            ? 0
            : a.isValidMatrixIdStrict() && !b.isValidMatrixIdStrict()
            ? -1
            : 1,
      );
    return <PopupMenuEntry<Object>>[
      // METAL: first entry goes to the METAL Connect home.
      const PopupMenuItem(
        value: SettingsAction.metalConnect,
        child: Row(
          children: [
            Icon(Icons.connecting_airports_outlined),
            SizedBox(width: 18),
            Text('METAL Connect'),
          ],
        ),
      ),
      PopupMenuItem(
        value: SettingsAction.newGroup,
        child: Row(
          children: [
            const Icon(Icons.group_add_outlined),
            const SizedBox(width: 18),
            Text(L10n.of(context).createGroup),
          ],
        ),
      ),
      PopupMenuItem(
        value: SettingsAction.setStatus,
        child: Row(
          children: [
            const Icon(Icons.edit_outlined),
            const SizedBox(width: 18),
            Text(L10n.of(context).setStatus),
          ],
        ),
      ),
      if (AppConfig.canInviteUsers) // METAL
        PopupMenuItem(
          value: SettingsAction.invite,
          child: Row(
            children: [
              Icon(Icons.adaptive.share_outlined),
              const SizedBox(width: 18),
              Text(L10n.of(context).inviteContact),
            ],
          ),
        ),
      // METAL: no archive entry.
      /* PopupMenuItem(
        value: SettingsAction.archive,
        child: Row(
          children: [
            const Icon(Icons.archive_outlined),
            const SizedBox(width: 18),
            Text(L10n.of(context).archive),
          ],
        ),
      ),*/
      PopupMenuItem(
        value: SettingsAction.settings,
        child: Row(
          children: [
            const Icon(Icons.settings_outlined),
            const SizedBox(width: 18),
            Text(L10n.of(context).settings),
          ],
        ),
      ),
      // METAL: no "support FluffyChat" entry.
      /* PopupMenuItem(
        value: SettingsAction.support,
        child: Row(
          children: [
            Icon(Icons.favorite, color: Colors.red),
            const SizedBox(width: 18),
            Text(L10n.of(context).supportFluffyChat),
          ],
        ),
      ),*/
      const PopupMenuDivider(),
      for (final bundle in bundles) ...[
        if (matrix.accountBundles[bundle]!.length != 1 ||
            matrix.accountBundles[bundle]!.single!.userID != bundle)
          PopupMenuItem(
            value: null,
            child: Column(
              crossAxisAlignment: .start,
              mainAxisSize: .min,
              children: [
                Text(
                  bundle!,
                  style: TextStyle(
                    color: _savedTextTheme?.titleMedium!.color, // METAL
                    fontSize: 14,
                  ),
                ),
                const Divider(height: 1),
              ],
            ),
          ),
        ...matrix.accountBundles[bundle]!
            .whereType<Client>()
            .where((client) => client.isLogged())
            .map(
              (client) => PopupMenuItem(
                value: client,
                child: FutureBuilder<Profile?>(
                  future: client.fetchOwnProfile(),
                  builder: (context, snapshot) {
                    final displayname =
                        snapshot.data?.displayName ?? client.userID!.localpart!;
                    return Row(
                      key: ValueKey('switch_account_$displayname'),
                      children: [
                        Avatar(
                          mxContent: snapshot.data?.avatarUrl,
                          name: displayname,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            displayname,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 12),
                        // METAL: no bundle edit button.
                        /* IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => controller.editBundlesForAccount(
                            client.userID,
                            bundle,
                          ),
                        ), */
                      ],
                    );
                  },
                ),
              ),
            ),
      ],
      if (AppConfig.canAddAccounts) // METAL
        PopupMenuItem(
          value: SettingsAction.addAccount,
          child: Row(
            children: [
              const Icon(Icons.person_add_outlined),
              const SizedBox(width: 18),
              Text(L10n.of(context).addAccount),
            ],
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final matrix = _savedMatrix ?? Matrix.of(context); // METAL
    final client = Result(() => matrix.client).asValue?.value;

    var clientCount = 0;
    matrix.accountBundles.forEach((key, value) => clientCount += value.length);
    return FutureBuilder<Profile>(
      future: client?.isLogged() == true ? client?.fetchOwnProfile() : null,
      builder: (context, snapshot) => Material(
        clipBehavior: Clip.hardEdge,
        borderRadius: BorderRadius.circular(99),
        color: Colors.transparent,
        // METAL: showMenu from a tap, instead of upstream's PopupMenuButton
        // (see the class comment).
        child: GestureDetector(
          key: _buttonKey,
          onTap: () async {
            if (!mounted) return;

            final renderBox =
                _buttonKey.currentContext!.findRenderObject() as RenderBox;
            final offset = renderBox.localToGlobal(Offset.zero);
            final size = renderBox.size;

            final selectedValue = await showMenu(
              context: context,
              position: RelativeRect.fromLTRB(
                offset.dx,
                offset.dy + size.height,
                offset.dx + size.width,
                offset.dy + size.height,
              ),
              items: _bundleMenuItems(context),
            );

            if (selectedValue != null && mounted) {
              await _clientSelected(selectedValue, this.context);
            }
          },
          child: Center(
            // METAL: upstream's key, kept so the integration flows find the
            // button.
            key: const Key('accounts_and_settings_buttons'),
            child: Avatar(
              mxContent: snapshot.data?.avatarUrl,
              name: snapshot.data?.displayName ?? client?.userID?.localpart,
              size: 32,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _clientSelected(Object object, BuildContext context) async {
    if (!mounted) return; // METAL

    if (object is Client) {
      widget.controller.setActiveClient(object);
    } else if (object is String) {
      widget.controller.setActiveBundle(object);
    } else if (object is SettingsAction) {
      // METAL: navigate on the next frame, after the menu route has closed.
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        switch (object) {
          // METAL
          case SettingsAction.metalConnect:
            context.go(AppConfig.metalConnectRoutePath);
            break;
          case SettingsAction.addAccount:
            if (!context.mounted) return;
            context.go('/rooms/settings/addaccount');
            break;
          case SettingsAction.newGroup:
            context.go('/rooms/newgroup');
            break;
          case SettingsAction.invite:
            FluffyShare.shareInviteLink(context);
            break;
          // METAL: no SettingsAction.support (upstream opened fluffychat.im).
          case SettingsAction.settings:
            context.go('/rooms/settings');
            break;
          case SettingsAction.archive:
            context.go('/rooms/archive');
            break;
          case SettingsAction.setStatus:
            widget.controller.setStatus();
            break;
        }
      });
    }
  }
}

enum SettingsAction {
  addAccount,
  newGroup,
  setStatus,
  invite,
  //support, // METAL: removed
  settings,
  archive,
  metalConnect, // METAL
}
