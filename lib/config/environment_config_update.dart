// SPDX-FileCopyrightText: 2025-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

class EnvironmentConfigUpdate {
  final String? defaultHomeserver;
  final String? defaultSSOProvider;
  final String? ssoClientId;
  final String? odooBaseUrl;
  final String? odooState;

  EnvironmentConfigUpdate({
    this.defaultHomeserver,
    this.defaultSSOProvider,
    this.ssoClientId,
    this.odooBaseUrl,
    this.odooState,
  });
}
