#!/usr/bin/env bash
# Stop one app's local e2e stack: ./tools/e2e/kill.sh <fintech|insurance|healthcare>
# --project-name ensures only this stack is touched, never any other docker compose project on the machine.
set -euo pipefail

APP="${1:-}"
case "$APP" in
  fintech | insurance | healthcare) ;;
  *)
    echo "usage: $0 <fintech|insurance|healthcare>" >&2
    exit 2
    ;;
esac
export APP

cd "$(dirname "$0")/../.."
# The compose file names the container user by these; `down` only needs them set.
PROJECT_ROOT=$(pwd)
HOST_ID=$(id -u)
HOST_GID=$(id -g)
export PROJECT_ROOT HOST_ID HOST_GID
# The ports the compose file interpolates (from this run's cache, or the defaults).
# shellcheck source=/dev/null
source tools/e2e_env_vars.sh

echo "### Stopping agentic-lab-${APP}-e2e stack ###"
docker compose \
  -f tools/e2e/docker_compose.yml \
  --project-name "agentic-lab-${APP}-e2e" \
  down --timeout 15 || true

# Clear the e2e port cache so a fresh run reassigns ports.
rm -f "$_E2E_PORTS_CACHE" "$_E2E_PORTS_CACHE.lock"

echo "### agentic-lab-${APP}-e2e stack stopped ###"
