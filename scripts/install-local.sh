#!/usr/bin/env bash
# Build the current checkout and install it into local VS Code (fork workflow).
# Usage: scripts/install-local.sh [--code <path-to-code-cli>]
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

CODE_BIN="code"
if [[ "${1:-}" == "--code" && -n "${2:-}" ]]; then
  CODE_BIN="$2"
fi

if ! command -v "$CODE_BIN" >/dev/null 2>&1; then
  echo "error: '$CODE_BIN' not found on PATH" >&2
  exit 1
fi

npm ci
npm run compile
npx --yes @vscode/vsce package -o extension.vsix

"$CODE_BIN" --install-extension extension.vsix --force

cat <<EOF

Installed $(node -p "require('./package.json').version") from branch $(git rev-parse --abbrev-ref HEAD) @ $(git rev-parse --short HEAD).
Reload VS Code (Developer: Reload Window) to activate it.
Tip: turn off auto-update for this extension (Extensions view > gear > uncheck
"Auto Update") so the Marketplace build does not replace your fork build.
EOF
