// SPDX-FileCopyrightText: 2025-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/utils/matrix_sdk_extensions/matrix_locals.dart';
import 'package:fluffychat/widgets/avatar.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The room picker the image viewer's forward button opens
/// (`ImageViewerController.forwardAction`). Pops with the id of the chosen
/// room. It mounts its own [Matrix] from [clients] and [store], so it can be
/// shown from a context that has none above it.
class RoomSelectionDialog extends StatefulWidget {
  final List<Client> clients;
  final SharedPreferences store;
  final Map<String, dynamic> content;

  const RoomSelectionDialog({
    required this.clients,
    required this.store,
    required this.content,
    super.key,
  });

  @override
  State<RoomSelectionDialog> createState() => _RoomSelectionDialogState();
}

class _RoomSelectionDialogState extends State<RoomSelectionDialog> {
  final TextEditingController _filterController = TextEditingController();
  String? selectedRoomId;

  void _toggleRoom(String roomId) {
    setState(() {
      selectedRoomId = roomId;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Matrix(
      clients: widget.clients,
      store: widget.store,
      listensToClients: false,
      child: Builder(
        builder: (matrixContext) {
          final client = Matrix.of(matrixContext).client;
          final theme = Theme.of(context);
          final rooms = client.rooms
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
              title: Text(L10n.of(context).share),
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    controller: _filterController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: theme.colorScheme.secondaryContainer,
                      border: OutlineInputBorder(
                        borderSide: BorderSide.none,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      contentPadding: EdgeInsets.zero,
                      hintText: L10n.of(context).search,
                      prefixIcon: const Icon(Icons.search),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: rooms.length,
                    itemBuilder: (context, i) {
                      final room = rooms[i];
                      final displayname = room.getLocalizedDisplayname(
                        MatrixLocals(L10n.of(context)),
                      );
                      final filterOut = !displayname.toLowerCase().contains(
                        filter,
                      );
                      if (filterOut && selectedRoomId != room.id) {
                        return const SizedBox.shrink();
                      }
                      return ListTile(
                        leading: Avatar(
                          mxContent: room.avatar,
                          name: displayname,
                        ),
                        title: Text(displayname),
                        trailing: Radio<String>(
                          value: room.id,
                          // ignore: deprecated_member_use
                          groupValue: selectedRoomId,
                          // ignore: deprecated_member_use
                          onChanged: (_) => _toggleRoom(room.id),
                        ),
                        onTap: () => _toggleRoom(room.id),
                      );
                    },
                  ),
                ),
              ],
            ),
            bottomNavigationBar: selectedRoomId == null
                ? null
                : Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop(selectedRoomId);
                      },
                      child: Text(L10n.of(context).forward),
                    ),
                  ),
          );
        },
      ),
    );
  }
}
