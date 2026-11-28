#!/bin/sh
# Point this clone at tracked hooks so commits/pushes are scanned locally.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd)
cd "$ROOT"

chmod +x .githooks/pre-commit .githooks/pre-push 2>/dev/null || true
chmod +x scripts/security/*.sh 2>/dev/null || true

git config core.hooksPath .githooks
echo "Git hooksPath set to .githooks (pre-commit + pre-push run verify-deploy-configs.sh)"