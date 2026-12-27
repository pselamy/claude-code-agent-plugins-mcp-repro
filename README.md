# Claude Code skips MCP servers in Agent Plugins 1.0.0 packages

The [Agent Plugins 1.0.0](https://agent-plugins.org) standard puts MCP servers in `mcp.json` at the plugin root. Claude Code loads the skills from such a package, but skips its MCP servers without a warning. It reads `.mcp.json`.

![Recording: the package shows 0 MCP servers, then 1 after mcp.json is renamed to .mcp.json](demo.gif)

## Run it

```bash
git clone https://github.com/pselamy/claude-code-agent-plugins-mcp-repro
cd claude-code-agent-plugins-mcp-repro
./repro.sh
```

You need Claude Code and bash. No sign-in is needed. The script works in temporary folders and does not read or change your Claude settings. The demo server is just `cat`, and it is never used.

The [Actions tab](https://github.com/pselamy/claude-code-agent-plugins-mcp-repro/actions) shows the same run on a clean machine.

## Result

```text
Claude Code: 2.1.358 (Claude Code)

1. Strict validation of the package:
✔ Validation passed

2. Installed as the standard says, with mcp.json:
  Skills (1)  hello
  MCP servers (0)

3. Same package, mcp.json renamed to .mcp.json:
  Skills (1)  hello
  MCP servers (1)  demo  (tool schemas resolved at runtime; not counted)

REPRODUCED: the MCP server in mcp.json was skipped without a warning.
```
