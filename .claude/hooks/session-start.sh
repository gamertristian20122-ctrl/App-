#!/bin/bash
set -euo pipefail

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

cd "${CLAUDE_PROJECT_DIR:-.}"

# Install ffmpeg and fonts if missing (needed for worker media tests)
if ! dpkg -s fonts-dejavu-core >/dev/null 2>&1; then
  apt-get update
  apt-get install -y --no-install-recommends ffmpeg fonts-dejavu-core
fi

# Enable corepack so pnpm is available at the pinned version
corepack enable

# Install node_modules only if dependency manifests changed since last install
hashes=node_modules/.session-start.sha256
if ! sha256sum --check --status "$hashes" 2>/dev/null; then
  rm -f "$hashes"

  pnpm install

  sha256sum \
    .claude/hooks/session-start.sh \
    package.json \
    pnpm-lock.yaml \
    pnpm-workspace.yaml \
    apps/web/package.json \
    apps/worker/package.json \
    packages/core/package.json \
    packages/db/package.json \
    packages/mcp/package.json \
    packages/posting/package.json \
    packages/services/package.json \
    packages/storage/package.json \
    packages/transcription/package.json \
    2>/dev/null > "$hashes" || rm -f "$hashes"
fi
