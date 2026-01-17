---
description: Kanban task management with vibe_kanban MCP - create, track, and manage tasks
---

# Kanban Workflow

Complete guide for managing tasks with the vibe_kanban MCP server.

---

## Quick Reference

### List Projects
```
mcp_vibe_kanban_list_projects
```

### List Tasks
```
mcp_vibe_kanban_list_tasks
  project_id: "[PROJECT_ID]"
  status: "todo" | "inprogress" | "inreview" | "done" (optional)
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
  description: "Detailed description with acceptance criteria"
```

### Update Task
```
mcp_vibe_kanban_update_task
  task_id: "[TASK_ID]"
  status: "todo" | "inprogress" | "inreview" | "done" | "cancelled"
  title: "New title" (optional)
  description: "New description" (optional)
```

### Delete Task
```
mcp_vibe_kanban_delete_task
  task_id: "[TASK_ID]"
```

---

## Workflows

### 1. Project Onboarding

1. **Check existing projects**
   ```
   mcp_vibe_kanban_list_projects
   ```

2. **Create initial tasks**
   - Setup development environment
   - Code analysis and documentation
   - CI/CD configuration

3. **Import existing issues** as tasks

### 2. Task Lifecycle

```
todo → inprogress → inreview → done
                  ↘ cancelled
```

1. **Create** task with clear acceptance criteria
2. **Start** work, update to `inprogress`
3. **Complete** work, update to `inreview`
4. **Review** and close, update to `done`

### 3. Work Orchestration

1. **Plan**: Break objective into independent tasks
2. **Create**: Add tasks with descriptions and criteria
3. **Execute**: Work on tasks, update status regularly
4. **Review**: Validate completed work
5. **Close**: Mark done, document lessons learned

---

## Task Templates

### Bug Fix
```
Title: [BUG] Component - Brief description
Description:
- Steps to reproduce
- Expected vs actual behavior
- Error messages/logs
Acceptance: Bug fixed, tests pass, no regressions
```

### Feature
```
Title: [FEAT] Component - Feature description
Description:
- User story
- Technical requirements
- Dependencies
Acceptance: Implemented, tested, documented
```

### Refactor
```
Title: [REFACTOR] Component - What is being refactored
Description:
- Current problems
- Proposed solution
- Benefits and risks
Acceptance: Code cleaner, tests pass, performance maintained
```

---

## Status Reporting

Use format: **Status** → **Blocker** → **Next Step**

Example:
```
Status: 3/5 tasks complete, 1 in progress
Blocker: Waiting for API credentials
Next Step: Complete auth integration once unblocked
```

---

## Best Practices

- Keep tasks small (1-2 days max)
- Include clear acceptance criteria
- Update status promptly
- Mark blockers immediately
- Document decisions in task descriptions
