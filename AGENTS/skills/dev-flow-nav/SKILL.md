---
name: dev-flow-nav
description: Use when the task involves spawning or delegating to a child agent in pi, or running subagent-driven or parallel-agent development.
---

# Delegation skills

Expand `~` to the home directory. Read the row that matches the task, then that file.

| The task | Skill | File |
|---|---|---|
| Spawn one child: choose the path, prove the context it receives, read its tool allow list, judge what it returned | subagent-delegation | `~/.agents/skills/subagent-delegation/SKILL.md` |
| A brief that spans several tasks, with a coder handoff, checkpoints, or supervision without progress messages | subagent-driven-development | `~/.agents/skills/subagent-driven-development/SKILL.md` |

The boundary is the number of tasks: one child is `subagent-delegation`, and a brief with more than
one task is `subagent-driven-development`. Two independent tasks run as two children in one call,
each spawned with `wait: false`.
