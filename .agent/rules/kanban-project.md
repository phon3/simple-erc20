---
trigger: always
description: Core project workflow using Antigravity orchestration with Kanban MCP for task management.
---

# Kanban-Managed Project

## Project Overview
This project uses Antigravity as orchestrator and Kanban MCP server for task execution and management. Work is broken down into independent tasks that flow through: Planning → Kanban → Execution → Review.

## Architecture
- Orchestration: Antigravity with planning capabilities
- Task Management: Kanban MCP server (vibe_kanban)
- Execution: Various AI agents (Claude Code, Codex, Gemini, etc.)
- Review: Antigravity validates completed work
- Communication: Tasks update through Kanban status

## Key Components
- `/` - Main project directory
- `.agent/` - Antigravity configurations, rules, workflows, and skills
- Kanban Project ID: [PROJECT_ID]
- Task templates in Kanban
- Integration scripts

## Development Workflow
1. **Planning Phase** (Windsurf)
   - Analyze requirements
   - Break into tasks
   - Create Kanban tickets
   - Set dependencies

2. **Execution Phase** (Kanban)
   - Workers pick up tasks
   - Update progress in Kanban
   - Mark blockers
   - Complete work

3. **Review Phase** (Antigravity)
   - Check completed tasks
   - Validate acceptance criteria
   - Create follow-up tasks
   - Close tickets

## Kanban Integration
- Project ID: Use `mcp_vibe_kanban_list_projects` to get project IDs
- Task Status: todo → inprogress → inreview → done
- Executors: CLAUDE_CODE, CODEX, GEMINI, CURSOR_AGENT, OPENCODE
- Repositories: [List repo URLs and branches]

## Common Workflows
- `/kanban-orchestration` - Plan and execute work through Kanban
- `/kanban-onboarding` - Set up new project with Kanban
- `/kanban-task-management` - Manage task lifecycle
- `/start-feature` - Begin new feature (creates Kanban tasks)
- `/test-cycle` - Run tests (creates test tasks in Kanban)

## Task Creation Guidelines
- Each task should be independent
- Include clear acceptance criteria
- Add necessary context and links
- Set appropriate priority
- Assign to correct project

## MCP Kanban Commands

Use the `vibe_kanban` MCP server tools:

### List Projects
```
mcp_vibe_kanban_list_projects
```

### List Tasks in a Project
```
mcp_vibe_kanban_list_tasks
  project_id: "[PROJECT_ID]"
  status: "todo" | "inprogress" | "inreview" | "done" | "cancelled" (optional)
```

### Get Task Details
```
mcp_vibe_kanban_get_task
  task_id: "[TASK_ID]"
```

### Create Task
```
mcp_vibe_kanban_create_task
  project_id: "[PROJECT_ID]"
  title: "Task title"
  description: "Task description" (optional)
```

### Update Task Status
```
mcp_vibe_kanban_update_task
  task_id: "[TASK_ID]"
  status: "todo" | "inprogress" | "inreview" | "done" | "cancelled"
```

### Start Workspace Session
```
mcp_vibe_kanban_start_workspace_session
  task_id: "[TASK_ID]"
  executor: "CLAUDE_CODE" | "CODEX" | "GEMINI" | "CURSOR_AGENT" | "OPENCODE"
  repos: [{"url": "repo-url", "branch": "main"}]
```

## Status Reporting
Use format: **Status** → **Blocker** → **Next Step**
- Status: [X/Y tasks complete, Z in progress]
- Blocker: [Check Kanban for blockers]
- Next Step: [Based on Kanban priorities]

## Best Practices
- Keep tasks small and focused
- Update task status regularly
- Use comments for progress
- Mark blockers immediately
- Review all completed work
- Document decisions in tasks

## Getting Help
- Check Kanban board for status
- Use /workflows for common operations
- Review task history in Kanban
- Check AGENTS.md for project context

## Browser Automation
Use agent-browser for testing web interfaces and workflows.

> ⚠️ **Windows**: Use the `agentb` alias (Node.js wrapper) due to CLI bug.

```powershell
agentb open "https://project-url.com"
agentb snapshot -i           # Get interactive elements
agentb click @e1             # Click by ref
agentb fill @e2 "text"       # Fill form field
agentb screenshot workflow-test.png
agentb close
```

Task execution agents can use agent-browser for:
- Testing deployed features
- Automating repetitive web tasks
- Capturing screenshots for documentation
- Validating UI changes

## Log Analysis
Use tailspin for monitoring and debugging logs:
```powershell
tspin application.log  # View with highlighting
tspin -f application.log  # Follow logs in real-time
kubectl logs pod -f | tspin  # Kubernetes logs
docker-compose logs -f | tspin  # Docker logs
```

Task execution agents should:
- Pipe command output through tspin for better readability
- Use tailspin when reviewing build or deployment logs
- Include highlighted logs in task documentation when relevant
