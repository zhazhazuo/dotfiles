# Fixer brief

One child holds the fixes for the whole loop. It takes the next round as a revision of the same
target, so it remembers which findings it already settled.

## Spawn once

- Type: `coder`. Run `agent_types` first, and use the type that owns implementation today.
- Path: `/<topic>-quality-fix`, a leading slash and no `/root` prefix. That path starts a fresh
  child. `/root/<name>` forks this conversation, and the forked child answers the thread instead of
  the brief.
- Mode: `wait: false`, then end the turn. Completion arrives as a message event.

## The brief

State these fields, in this order. Keep it short, because a long invented brief makes the child
answer the brief.

| Field | What it holds |
|---|---|
| `scope` | the exact paths, and the base branch for the diff |
| `findings` | the finding list, verbatim, with `F<n>`, gate, path, line, breaks, evidence, repair |
| `rules` | the three gate file paths, so the child holds the rules it is repairing against |
| `commands` | the test, build, and lint command with the exact invocation |
| `done` | what the child hands back: the changed paths, the command output, and each finding by number |

Add these instructions in the brief:

- Fix the listed findings and nothing else. A defect outside the list comes back as a note.
- Spawn no agent. Change no file outside `scope`.
- Weaken no test. Delete a test only for the row its finding names:
  - No real bug: delete it, and write no scenario.
  - A real bug the E2E suite already catches: delete it, and name that scenario.
  - A real bug the E2E suite misses: write the scenario, prove it catches the fault, then delete the test.
- Add no comment that narrates the change.

## Read the result yourself

1. `agent_output` for the final answer.
2. `git status` and `git diff --stat` on the scope paths.
3. Send the `commands` as background jobs, as step 2 of the loop does, and record the exit codes.
4. Review the new diff from scratch, with `references/gate-findings.md`. The child's claim that it
   fixed a finding is not the review.

## Send the next round

`agent_steer` on the same path. Three rules hold for every round.

- Name each finding it settled and each one that survived. A finding number is the handle: "F3
  survives. Your rename left the old symbol at line 214."
- Send the round's findings, not a diff of them. The child repairs the list it is handed.
- Never send "is that fine now". A verdict asked for without a change is a request for agreement.

A new scope takes a new child, and the retained child is stopped.

## Recoveries

| What came back | What to do |
|---|---|
| narration about tooling, or a report that a task is running | steer: "Return the changed paths, the command output, and each finding by number. Spawn nothing." |
| a repair outside `scope` | revert that hunk, restate `scope`, and ask for the listed findings again |
| a deleted or skipped test | put the test back, and send the finding with the deletion forbidden |
| a passing command with a failing gate item | send the gate item by name, with the search or the swapped arguments that fail |
| a fix that contradicts a gate rule | send the rule text, and ask for the smallest repair that holds it |
| two rounds with no change on one finding | stop the round, and report that finding open with the reason |