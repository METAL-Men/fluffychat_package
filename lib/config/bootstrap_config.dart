// SPDX-FileCopyrightText: 2025-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app_config_update.dart';
import 'environment_config_update.dart';

class FluffyChatBootstrapConfig {
  final ThemeData Function(BuildContext, Brightness, Color? seedColor)?
  themeBuilder;
  final List<RouteBase> Function()? routes;
  final AppConfigUpdate? appConfigUpdate;
  final EnvironmentConfigUpdate? productionConfigUpdate;
  final EnvironmentConfigUpdate? sandboxConfigUpdate;

  FluffyChatBootstrapConfig({
    this.themeBuilder,
    this.routes,
    this.appConfigUpdate,
    this.productionConfigUpdate,
    this.sandboxConfigUpdate,
  });
}
