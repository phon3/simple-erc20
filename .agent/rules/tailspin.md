---
trigger: model_decision
description: Use tailspin (tspin) for enhanced log viewing and debugging. It automatically highlights dates, URLs, IPs, severity levels, and other common log patterns.
---

# Log Highlighting with Tailspin



## Quick Usage
```bash
# View logs with highlighting
tspin application.log

# Follow logs in real-time
tspin -f application.log

# Pipe command output
kubectl logs pod --follow | tspin

# Run command directly
tspin --exec='docker logs container'
```

## Integration
- Pipe any log output through `tspin` for instant highlighting
- Use with `grep` for filtered, highlighted results
- Combine with `less -R` for paginated, colored output
- Works with stderr: `command 2>&1 | tspin`