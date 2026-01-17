---
description: CLI file search tools reference (rg, fzf, fd) for terminal scripting
---

# File Search CLI Reference

> **Note**: The agent uses built-in `grep_search` and `find_by_name` tools automatically. This workflow is for your terminal use.

## Installation
// turbo
```powershell
scoop install ripgrep fzf fd
```

## Quick Commands

### Find Files by Name (fd)
```powershell
fd "config"              # Files matching "config"
fd -e ts                 # TypeScript files
fd "test" src/           # Find in directory
fd -H "secret"           # Include hidden
```

### Search Contents (rg)
```powershell
rg "pattern"             # Search current dir
rg "TODO" --type ts      # Search in file type
rg -l "error"            # List files only
rg -i "config" -C 3      # Case-insensitive + context
```

### Interactive Selection (fzf)
```powershell
fd -e md | fzf           # Select markdown file
rg -l "pattern" | fzf    # Select from results
```

## Common Patterns

```powershell
# Config files
fd -e json -e yaml -e toml

# Test files
fd "test" -e ts -e js

# TODOs
rg "TODO|FIXME" --type ts

# Imports
rg "^import.*from" --type ts
```

## Custom Script
```powershell
.\.agent\scripts\file-suggestion.ps1 -Query "config"
```
