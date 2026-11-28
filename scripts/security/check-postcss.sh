#!/bin/sh
# Backward-compatible entry — full scan is in verify-deploy-configs.sh
exec "$(CDPATH= cd -- "$(dirname "$0")" && pwd)/verify-deploy-configs.sh"
