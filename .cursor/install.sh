#!/usr/bin/env bash
set -euo pipefail

# a10bridge is a legacy (pre-modules) Go project that uses GOPATH mode and the
# `dep` tool for dependency management. The repository root doubles as the
# GOPATH, and the application source lives under `src/a10bridge`, so imports
# such as `a10bridge/config` resolve against `$GOPATH/src/a10bridge`.

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export GOPATH="$REPO_ROOT"
export GO111MODULE=off
export PATH="$PATH:$GOPATH/bin"

# Persist the GOPATH-mode settings so the agent's interactive shells and
# terminals also default to the correct configuration.
go env -w GO111MODULE=off
go env -w GOPATH="$GOPATH"

mkdir -p "$GOPATH/bin"

# Install the `dep` dependency manager (matches the version used by CI) if it
# is not already available.
if [ ! -x "$GOPATH/bin/dep" ] && ! command -v dep >/dev/null 2>&1; then
  echo "Installing dep v0.5.4..."
  curl -fsSL -o "$GOPATH/bin/dep" \
    https://github.com/golang/dep/releases/download/v0.5.4/dep-linux-amd64
  chmod +x "$GOPATH/bin/dep"
fi

cd "$GOPATH/src/a10bridge"

# Fetch vendored dependencies at the exact revisions pinned in Gopkg.lock.
echo "Vendoring dependencies (dep ensure -vendor-only)..."
dep ensure -vendor-only -v

# Compile the application binary.
echo "Building a10bridge..."
go build -v .

echo "Install complete: a10bridge built at src/a10bridge/a10bridge"
