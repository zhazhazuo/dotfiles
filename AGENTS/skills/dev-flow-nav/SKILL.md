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
| One child holds a judgement across rounds: write the brief, spawn at a fresh path, reuse it for each revision, and run rounds until `stands` or round 10 | second-thought-loop | `~/.agents/skills/second-thought-loop/SKILL.md` |
| An approved plan goes to another capable agent as a markdown file, with the judgement left to it | handoff | `~/.agents/skills/handoff/SKILL.md` |

The boundary is the number of tasks: one child is `subagent-delegation`, and a brief with more than
one task is `subagent-driven-development`. Two independent tasks run as two children in one call,
each spawned with `wait: false`. A child that returns a judgement instead of work, and takes the
next round as a revision of the same target, is `second-thought-loop`. A file that hands a settled
plan to a trusted peer, with no checkpoints or stop rules, is `handoff`.
