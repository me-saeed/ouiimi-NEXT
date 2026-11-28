#!/bin/sh
# Push local master to origin/main using the server deploy key.
# If push fails (key removed from GitHub), register the key once:
#   export GITHUB_TOKEN="ghp_..."   # classic PAT with repo admin, or fine-grained admin
#   sh scripts/security/push-main-from-server.sh --register-key
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
PUBKEY_FILE="/root/.ssh/github_ouiimi_deploy.pub"

register_key() {
  if [ -z "${GITHUB_TOKEN:-}" ]; then
    echo "Set GITHUB_TOKEN to a PAT with permission to manage deploy keys, then run:" >&2
    echo "  GITHUB_TOKEN=... sh scripts/security/push-main-from-server.sh --register-key" >&2
    exit 1
  fi
  if [ ! -f "$PUBKEY_FILE" ]; then
    echo "Missing $PUBKEY_FILE" >&2
    exit 1
  fi
  KEY_BODY=$(tr -d '\n' < "$PUBKEY_FILE" | sed 's/"/\\"/g')
  TITLE="ouiimi-server-deploy-$(date +%Y-%m-%d)"
  curl -fsSL -X POST \
    -H "Authorization: Bearer ${GITHUB_TOKEN}" \
    -H "Accept: application/vnd.github+json" \
    -H "X-GitHub-Api-Version: 2022-11-28" \
    "https://api.github.com/repos/me-saeed/ouiimi-NEXT/keys" \
    -d "{\"title\":\"${TITLE}\",\"key\":\"${KEY_BODY}\",\"read_only\":false}" \
    && echo "Deploy key registered (write access)."
}

git remote set-url origin git@github.com:me-saeed/ouiimi-NEXT.git 2>/dev/null || true
export GIT_SSH_COMMAND="${GIT_SSH_COMMAND:-ssh -i /root/.ssh/github_ouiimi_deploy -o IdentitiesOnly=yes}"

case "${1:-}" in
  --register-key)
    register_key
    ;;
esac

sh scripts/security/verify-deploy-configs.sh
git push -u origin HEAD:main