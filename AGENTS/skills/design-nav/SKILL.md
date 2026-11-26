---
name: design-nav
description: Use when the task involves visual UI design or a design prototype, the design POC sandbox, shadcn/ui, components.json or presets, frontend aesthetics or typography, explaining an idea with diagrams, sketches, or HTML artifacts, or distilling a PRD or spec into traceable plain scenarios.
---

# Design skills

Expand `~` to the home directory. Find the moment the task is in, read the row that matches, then
that file.

## The look is not decided yet

| The task | Skill | File |
|---|---|---|
| Pick an aesthetic direction and a type scale for new UI, or reshape an existing one | frontend-design | `~/.agents/skills/frontend-design/SKILL.md` |
| A runnable Vite + React + shadcn/ui prototype, so screens can be discussed before they are built | visual-design-poc | `~/.agents/skills/visual-design-poc/SKILL.md` |

Not here: component code structure — state, handlers, and validation inside a component. That is
`dev-nav` → `structuring-ui-components`.

## The components are being built or repaired

| The task | Skill | File |
|---|---|---|
| Add, fix, compose, or configure shadcn/ui components, `components.json`, or a preset code | shadcn | `~/.agents/skills/shadcn/SKILL.md` |
| The detail that makes a component feel finished: hover and press states, borders, shadows, radius, icons, motion | craft-design-engineering | `~/.agents/skills/craft-design-engineering/SKILL.md` |

## An idea must become visible

| The task | Skill | File |
|---|---|---|
| Explain the topic in the conversation now, with a diagram, a code-shape sketch, or a focused HTML artifact | show-me | `~/.agents/skills/show-me/SKILL.md` |
| Deliver a file to share: PNG plus SVG, hand-planned layout, exact labels | draw-diagram-picture | `~/.agents/skills/draw-diagram-picture/SKILL.md` |

The boundary is the artifact. `show-me` explains in the reply. `draw-diagram-picture` produces a
picture another person opens.

## A document must become scenarios

| The task | Skill | File |
|---|---|---|
| Turn a PRD, proposal, or spec into plain scenarios with stable S-identifiers and source references | context-to-plain-scenarios | `~/.agents/skills/context-to-plain-scenarios/SKILL.md` |

Not here: scenarios that must be checked against the code, or a QA test plan for the current
implementation. That is `context-to-qa-scenarios` in `dev-nav`.
