// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:fluffychat/pages/chat/send_file_dialog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final png = Uint8List.fromList([1, 2, 3]);

  test('an edited image keeps its file name, as PNG', () {
    final original = XFile.fromData(
      Uint8List(4),
      path: 'metal_photo.jpg',
      mimeType: 'image/jpeg',
    );
    expect(original.name, 'metal_photo.jpg');

    final edited = editedImageFile(original, png);

    // An empty name sends an m.image with an empty body.
    expect(edited.name, 'metal_photo.png');
    expect(edited.mimeType, 'image/png');
  });

  test('a name without an extension gets .png', () {
    final original = XFile.fromData(Uint8List(4), path: 'photo');
    expect(editedImageFile(original, png).name, 'photo.png');
  });
}
