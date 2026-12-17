#!/usr/bin/env bash

# SPDX-FileCopyrightText: 2025-Present METAL Men LLC
#
# SPDX-License-Identifier: AGPL-3.0-or-later

# METAL: Synapse's default rc_* limits rate-limit the per-flow user-2 logins
# (M_LIMIT_EXCEEDED by the 3rd METAL flow) and the invites to user 2. Both
# integration jobs (METAL CI and upstream's Pull Request Workflow) run the
# METAL flows, so both run this before ./scripts/prepare_integration_test.sh,
# which mounts homeserver.yaml into Synapse. Run it in a CI checkout only:
# homeserver.yaml in git stays as upstream has it.
set -euo pipefail

cat >> integration_test/synapse/data/homeserver.yaml <<'EOF'

# METAL CI: generous rate limits for the integration run.
rc_login:
  address:
    per_second: 1000
    burst_count: 1000
  account:
    per_second: 1000
    burst_count: 1000
  failed_attempts:
    per_second: 1000
    burst_count: 1000
rc_message:
  per_second: 1000
  burst_count: 1000
rc_registration:
  per_second: 1000
  burst_count: 1000
rc_joins:
  local:
    per_second: 1000
    burst_count: 1000
  remote:
    per_second: 1000
    burst_count: 1000
# Every METAL flow invites the same user 2; the default
# rc_invites.per_user burst is 5 (429 on the 6th invite).
rc_invites:
  per_room:
    per_second: 1000
    burst_count: 1000
  per_user:
    per_second: 1000
    burst_count: 1000
  per_issuer:
    per_second: 1000
    burst_count: 1000
EOF
