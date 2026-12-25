---
name: dev-nav
description: Use when the task writes, changes, debugs, or verifies code — mapping code before a change, ratifying a decision, deriving QA scenarios, naming an export, restructuring a React or Vue component, mocking a missing endpoint, finding a root cause, running the comment, test and name gates on a finished change, pruning low-signal tests, or removing narration comments.
---

# Dev skills

Expand `~` to the home directory. A section is one moment of code work. Find the moment the task
is in, read the row that matches it, then that file. The first section is not the default entry:
most tasks start in the middle.

## The code is not mapped

| The task | Skill | File |
|---|---|---|
| A question about the codebase that needs a map before any file is read, or which ripwire skill fits | ripwire-router | `~/.agents/skills/ripwire-router/SKILL.md` |

Not here: a symbol you can already locate, a test added to a known target, a question about code
you just read. `ripwire-router` maps every other ripwire moment itself (callers, layers, security,
performance, handoff, cold start), so this file routes none of them one by one.

## A decision waits for the human

| The task | Skill | File |
|---|---|---|
| Settle the decisions a design session produced before a document, a plan, or the code is finalized | alignment-quiz | `~/.agents/skills/alignment-quiz/SKILL.md` |

Not here: grilling the plan, or asking the human to pick between options. Both are `ops-nav`.

## The observable behavior is not written down

| The task | Skill | File |
|---|---|---|
| Compare a spec, PRD, or bug report against the code and write the QA scenarios with stable S-identifiers | context-to-qa-scenarios | `~/.agents/skills/context-to-qa-scenarios/SKILL.md` |
| Draft or iterate the root design kit for a project | conformance-kit | `~/.agents/skills/conformance-kit/SKILL.md` |
| Write executable member cases into a kit | conformance-kit-write | `~/.agents/skills/conformance-kit-write/SKILL.md` |

Not here: scenarios drawn from a document alone, with no code comparison. That is
`context-to-plain-scenarios` in `design-nav`.

## The code is being written

| The task | Skill | File |
|---|---|---|
| Name, place, or expose a function, type, constant, file, error message, or doc comment so one search finds it | write-discoverable-code | `~/.agents/skills/write-discoverable-code/SKILL.md` |
| Create or refactor a React or Vue component, or a component that mixes render markup with state, handlers, or validation | structuring-ui-components | `~/.agents/skills/structuring-ui-components/SKILL.md` |
| A frontend needs an endpoint that does not exist yet | api-mock | `~/.agents/skills/api-mock/SKILL.md` |

Not here: visual direction, typography, shadcn components, or a prototype to discuss screens. All
four are `design-nav`.

## A failure has no explanation

| The task | Skill | File |
|---|---|---|
| A crash, exception, wrong output, failing test, or error string, with no known responsible code | ripwire-find-bug | `~/.agents/skills/ripwire-find-bug/SKILL.md` |

## A finished change must clear the bar

| The task | Skill | File |
|---|---|---|
| A finished diff, branch, or set of files must pass the comment, test, and name gates, with one fixer agent until a review round finds nothing | code-quality-gate | `~/.agents/skills/code-quality-gate/SKILL.md` |

Not here: one gate on its own. The gate files hold their own rows below.

## The finished work must get smaller

| The task | Skill | File |
|---|---|---|
| A suite that asserts mocks, tautologies, implementation details, or framework behavior, on a repository where E2E is the safety net | prune-low-signal-tests | `~/.agents/skills/prune-low-signal-tests/SKILL.md` |
| A comment in the diff or the named files that restates the code, or a suppression with no live reason | no-comments | `~/.agents/skills/no-comments/SKILL.md` |

Not here: a test for existing code that has none. That is `ripwire-write-tests`, reached through
`ripwire-router`.

## Notes

- An independent verdict on a finished branch with no gate to clear is delegation: `dev-flow-nav`.
  A verdict that ends in repairs is the gate above.
- Before implementing, name the command and observation that show the change works.
- Apply the comment definition in no-comments when writing a comment, and run no-comments as a gate through code-quality-gate on a finished diff.
- Use E2E as the default check. Add an isolated unit test only for a case E2E misses, and write it before the code.
