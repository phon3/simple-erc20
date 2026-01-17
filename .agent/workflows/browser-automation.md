---
description: agent-browser CLI reference for terminal-based browser automation scripts
---

# agent-browser CLI Reference

> **Note**: For in-conversation browser tasks, the agent uses the **built-in browser_subagent** automatically. This workflow is for terminal scripting only.

## Windows Setup
// turbo
```powershell
# One-time: Add agentb alias to PowerShell profile
Add-Content -Path $PROFILE -Value 'function agentb { node "$env:APPDATA\npm\agent-browser-win.mjs" @args }'
. $PROFILE
```

## Quick Commands
```powershell
agentb open "https://example.com"   # Navigate
agentb snapshot -i                   # Get interactive elements
agentb click @e5                     # Click by ref
agentb fill @e12 "text"              # Fill form
agentb screenshot ./page.png         # Capture
agentb close                         # Close browser
```

## Common Scripts

### Login Flow
```powershell
agentb open "https://app.example.com/login"
agentb fill "#username" "myuser"
agentb fill "#password" "mypassword"
agentb click "#login-button"
agentb wait ".dashboard"
agentb screenshot ./logged-in.png
agentb close
```

### Scrape Page
```powershell
agentb open "https://example.com"
agentb snapshot -ic > snapshot.txt
agentb close
```

## Options
| Option | Description |
|--------|-------------|
| `--session <name>` | Isolated session |
| `-i` | Interactive elements only |
| `-c` | Compact output |
| `--full` | Full page screenshot |
