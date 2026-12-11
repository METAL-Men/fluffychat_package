// SPDX-FileCopyrightText: 2026-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/config/app_config.dart';

/// Where to go right after a successful login.
///
/// Upstream always opens `/backup` ("Set up chat backup"). METAL runs with
/// encryption off (`AppConfig.canEncrypt == false`), so there is nothing to
/// back up and members go straight to the default logged-in route. The
/// `/backup` route itself stays reachable from Settings -> Security.
///
/// Every login path uses this: `MatrixState.getLoginClient`, the login page,
/// the SSO/OIDC homeserver check and the intro page. METAL Connect's own SSO
/// page uses it too. `scripts/metal_invariants.sh` forbids a direct
/// `go('/backup')` elsewhere.
String metalPostLoginRoute() =>
    AppConfig.canEncrypt ? '/backup' : AppConfig.defaultRoutePath;
