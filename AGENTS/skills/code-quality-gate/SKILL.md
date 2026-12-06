---
name: code-quality-gate
description: Use when a finished diff, branch, or named files must clear a code-quality gate before acceptance — "review the code quality", "run the quality gate", "make this pass no-comments and write-discoverable-code", "keep fixing until the gate is clean", or a loop where one fixer agent repairs findings until a review round returns none.
disable-model-invocation: true
---

# Code quality gate

The main session reviews. One fixer child repairs. The loop repeats until a review round returns
zero open findings.

## Three gates supply the findings

| Gate | The rule the review applies | Gate file |
|---|---|---|
| G1 comments | A comment states a foreign constraint, a public contract, or a tool directive. Every other comment goes, and the code that needed the words gets a reshape. | `~/.agents/skills/no-comments/SKILL.md` |
| G2 tests | A unit test stays only if it catches a real bug that the E2E suite misses. | `~/.agents/skills/prune-low-signal-tests/SKILL.md` |
| G3 names | Each export greps uniquely, and its definition states what the signature cannot. | `~/.agents/skills/write-discoverable-code/SKILL.md` |

Read the gate file in full before you review its scope. The table is the summary, not the rule.

A gate file holds its own delegation steps and its own acceptance rules. They supply findings, not
fixes. The loop has one fixer, so a report from a gate's own child enters as findings and the repair
still goes to that fixer.

## The loop

1. Fix the scope, the base branch, and the gate commands. Record `git rev-parse HEAD` and the diff
   stat.
2. Run the gate commands and record the exit codes. A red baseline stops the loop, and the report
   names the failing command with its output. No gate review starts on a red baseline, because G2
   reads the E2E result and a red suite answers every injection with a failure.
3. Review the scope against each gate. Read `references/gate-findings.md` for the review pass and
   the finding record.
4. No open finding: write the report from `references/report.md` and stop.
5. One or more findings: spawn the fixer once, with the brief in `references/fixer-brief.md`.
6. Review the new diff from scratch. The fixer's account of its own work is not a review.
7. Send the next round to the same child with `agent_steer`. A second scope takes a second child.
8. Record the round on the todo board: the number, the count per gate, and each finding with its
   `Breaks`, `Evidence`, `Repair`, and state. That record is how the next session reads the loop.
9. Stop at the first of two events: a round returns zero open findings, or one finding survives two
   rounds.

The round table is the evidence. The human decides whether the diff is acceptable.

## Constraints

- The main session writes no fix while the loop runs. A repair the fixer cannot make returns to the
  human as open work, with the reason.
- A finding needs a path, a line, the rule it breaks, and the smallest repair. Anything less is a
  note, and a note stays out of the gate.
- Never weaken a test to clear G2. Deleting a redundant unit test and skipping a failing E2E test
  are different acts.
- A gate command that a previous round ran stays in every later round. Dropping one hides a
  regression behind a smaller set.