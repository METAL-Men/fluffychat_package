// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:cross_file/cross_file.dart';
import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/config/themes.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/utils/matrix_sdk_extensions/matrix_locals.dart';
import 'package:fluffychat/widgets/adaptive_dialogs/show_ok_cancel_alert_dialog.dart';
import 'package:fluffychat/widgets/avatar.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:shared_preferences/shared_preferences.dart'; // METAL

abstract class ShareItem {}

class TextShareItem extends ShareItem {
  final String value;
  TextShareItem(this.value);
}

class ContentShareItem extends ShareItem {
  final Map<String, Object?> value;
  ContentShareItem(this.value);
}

class FileShareItem extends ShareItem {
  final XFile value;
  FileShareItem(this.value);
}

class ShareScaffoldDialog extends StatefulWidget {
  final List<ShareItem> items;

  // METAL: the clients and store to mount a Matrix from when there is none
  // above the dialog, and a context that has the GoRouter, to go to the
  // chosen room with.
  final List<Client>? clients;
  final SharedPreferences? store;
  final BuildContext? outerContext;

  const ShareScaffoldDialog({
    required this.items,
    this.clients,
    this.store,
    this.outerContext,
    super.key,
  });

  @override
  State<ShareScaffoldDialog> createState() => _ShareScaffoldDialogState();
}

class _ShareScaffoldDialogState extends State<ShareScaffoldDialog> {
  final TextEditingController _filterController = TextEditingController();

  String? selectedRoomId;

  void _toggleRoom(String roomId) {
    setState(() {
      selectedRoomId = roomId;
    });
  }

  Future<void> _forwardAction() async {
    final roomId = selectedRoomId;
    if (roomId == null) {
      throw Exception(
        'Started forward action before room was selected. This should never happen.',
      );
    }
    if (widget.items.any((item) => item is! FileShareItem)) {
      final consent = await showOkCancelAlertDialog(
        context: context,
        title: L10n.of(context).forwardCountMessages(widget.items.length),
        okLabel: L10n.of(context).forward,
        cancelLabel: L10n.of(context).cancel,
      );
      if (consent != OkCancelResult.ok) return;
    }
    if (!mounted) return;
    // METAL: the dialogs are closed through the Navigator, and the room is
    // opened in the next frame with a router found before the pop, or else
    // through outerContext. Upstream pops and goes through this context's
    // GoRouter. From here to the end of the method.
    final items = widget.items;
    final navigator = Navigator.of(context);

    // Try to get GoRouter before popping - it might be available in some contexts
    GoRouter? router;
    try {
      router = GoRouter.of(context);
    } catch (e) {
      // GoRouter not available in dialog context, will get it after popping
    }

    // Close all dialogs using Navigator
    while (navigator.canPop()) {
      navigator.pop();
    }

    // Navigate after dialogs are closed using post-frame callback
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Try to get GoRouter - prefer outerContext if provided, otherwise try navigator context
      final routerContext = widget.outerContext ?? navigator.context;

      try {
        if (router != null) {
          router.go('/rooms/$roomId', extra: items);
        } else if (routerContext.mounted) {
          GoRouter.of(routerContext).go('/rooms/$roomId', extra: items);
        } else {
          // Last resort: try navigator context
          GoRouter.of(navigator.context).go('/rooms/$roomId', extra: items);
        }
      } catch (e) {
        debugPrint('Failed to navigate to room $roomId: $e');
      }
    });
  }

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // METAL: with no Matrix above the dialog, one is mounted from the clients
    // and store the dialog was given. Upstream's build is _buildContent below.
    // Try to get Matrix context from parent, or use provided clients/store
    Widget content;
    try {
      final matrix = Matrix.of(context);
      // METAL: _buildContent is upstream's build, kept whole for merges.
      // ignore: avoid-returning-widgets
      content = _buildContent(matrix.client);
    } catch (e) {
      // If Matrix.of(context) fails, use the provided clients/store
      if (widget.clients == null || widget.store == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Error')),
          body: const Center(
            child: Text(
              'Matrix context not found. Please provide clients and store parameters.',
            ),
          ),
        );
      }

      return Matrix(
        clients: widget.clients!,
        store: widget.store!,
        // METAL: passive; the app's own Matrix handles the clients.
        listensToClients: false,
        child: Builder(
          builder: (context) {
            final matrix = Matrix.of(context);
            return _buildContent(matrix.client);
          },
        ),
      );
    }

    return content;
  }

  // METAL: upstream's build.
  Widget _buildContent(Client client) {
    final theme = Theme.of(context);
    final rooms = Matrix.of(context).client.rooms
        .where(
          (room) =>
              room.canSendDefaultMessages &&
              !room.isSpace &&
              room.membership == Membership.join,
        )
        .toList();
    final filter = _filterController.text.trim().toLowerCase();
    return Scaffold(
      appBar: AppBar(
        // METAL: closed through the Navigator.
        leading: Center(
          child: CloseButton(onPressed: () => Navigator.of(context).pop()),
        ),
        title: Text(L10n.of(context).share),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            toolbarHeight: 72,
            scrolledUnderElevation: 0,
            backgroundColor: Colors.transparent,
            automaticallyImplyLeading: false,
            title: TextField(
              controller: _filterController,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                filled: true,
                fillColor: theme.colorScheme.secondaryContainer,
                border: OutlineInputBorder(
                  borderSide: BorderSide.none,
                  borderRadius: BorderRadius.circular(99),
                ),
                contentPadding: EdgeInsets.zero,
                hintText: L10n.of(context).search,
                hintStyle: TextStyle(
                  color: theme.colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.normal,
                ),
                floatingLabelBehavior: FloatingLabelBehavior.never,
                prefixIcon: IconButton(
                  onPressed: () {},
                  icon: Icon(
                    Icons.search_outlined,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ),
          ),
          SliverList.builder(
            itemCount: rooms.length,
            itemBuilder: (context, i) {
              final room = rooms[i];
              final displayname = room.getLocalizedDisplayname(
                MatrixLocals(L10n.of(context)),
              );
              final value = selectedRoomId == room.id;
              final filterOut = !displayname.toLowerCase().contains(filter);
              if (!value && filterOut) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Opacity(
                  opacity: filterOut ? 0.5 : 1,
                  child: FutureBuilder(
                    future: room.loadHeroUsers(),
                    builder: (context, _) => CheckboxListTile.adaptive(
                      checkboxShape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(90),
                      ),
                      controlAffinity: ListTileControlAffinity.trailing,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppConfig.borderRadius,
                        ),
                      ),
                      secondary: Avatar(
                        mxContent: room.avatar,
                        name: displayname,
                        size: Avatar.defaultSize * 0.75,
                      ),
                      title: Text(
                        displayname,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        room.directChatMatrixID ??
                            L10n.of(context).countParticipants(
                              (room.summary.mJoinedMemberCount ?? 0) +
                                  (room.summary.mInvitedMemberCount ?? 0),
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      value: selectedRoomId == room.id,
                      onChanged: (_) => _toggleRoom(room.id),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: AnimatedSize(
        duration: FluffyThemes.animationDuration,
        curve: FluffyThemes.animationCurve,
        child: selectedRoomId == null
            ? const SizedBox.shrink()
            : Material(
                elevation: 8,
                shadowColor: theme.appBarTheme.shadowColor,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: ElevatedButton(
                      onPressed: _forwardAction,
                      child: Text(L10n.of(context).forward),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
