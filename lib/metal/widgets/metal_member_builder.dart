// SPDX-FileCopyrightText: 2025-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/metal/models/metal_member.dart';
import 'package:fluffychat/metal/services/metal_api.dart';
import 'package:flutter/material.dart';

class MetalMemberBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, MetalMember? metalMember) builder;
  final String? userId;

  const MetalMemberBuilder({required this.builder, this.userId, super.key});

  @override
  Widget build(BuildContext context) {
    final userId = this.userId;
    if (userId == null) return builder(context, null);

    return FutureBuilder<MetalMember>(
      future: MetalApi().fetchMetalMemberProfile(userId),
      builder: (context, snapshot) => builder(context, snapshot.data),
    );
  }
}
