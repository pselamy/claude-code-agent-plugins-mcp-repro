#!/usr/bin/env bash
# Shows that Claude Code skips MCP servers in an Agent Plugins 1.0.0 package.
# Uses temporary folders only. Does not read or change your Claude settings.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

show() { # folder, label
  export CLAUDE_CONFIG_DIR="$work/config-$2"
  mkdir -p "$CLAUDE_CONFIG_DIR"
  claude plugin marketplace add "$1" >/dev/null
  claude plugin install portable-demo@repro >/dev/null
  claude plugin details portable-demo | grep -E 'Skills|MCP servers'
}
count() { sed -nE 's/.*MCP servers \(([0-9]+)\).*/\1/p'; }

export CLAUDE_CONFIG_DIR="$work/config-validate"
mkdir -p "$CLAUDE_CONFIG_DIR" "$work/standard" "$work/renamed"
cp -R "$here/portable-demo" "$here/.claude-plugin" "$work/standard/"
cp -R "$here/portable-demo" "$here/.claude-plugin" "$work/renamed/"
mv "$work/renamed/portable-demo/mcp.json" "$work/renamed/portable-demo/.mcp.json"

echo "Claude Code: $(claude --version)"
echo
echo "1. Strict validation of the package:"
claude plugin validate --strict "$work/standard/portable-demo" | grep -i validation
echo
echo "2. Installed as the standard says, with mcp.json:"
a=$(show "$work/standard" standard); echo "$a"
echo
echo "3. Same package, mcp.json renamed to .mcp.json:"
b=$(show "$work/renamed" renamed); echo "$b"
echo
if [[ $(count <<<"$a") == 0 && $(count <<<"$b") == 1 ]]; then
  echo "REPRODUCED: the MCP server in mcp.json was skipped without a warning."
elif [[ $(count <<<"$a") == 1 ]]; then
  echo "NOT REPRODUCED: mcp.json was loaded. This looks fixed."
else
  echo "UNEXPECTED RESULT"; exit 1
fi
