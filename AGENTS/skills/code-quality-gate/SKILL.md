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

## The gates run at the same time

No gate pass reads another gate's findings, so the review runs the three at once. One gate after
another costs wall-clock time.

- Read the three gate files in one batch of tool calls.
- Send the gate commands as background jobs in the same message as the first review calls.
- Send the searches and reads for G1, G2, and G3 in one batch. A pass that needs a long command
  starts it as a job and sends its next review calls in the same message.
- Start a gate's own child as soon as the scope is fixed, and collect its report at the end.
- Merge the three finding lists when the last job ends. A finding keeps its gate and its id.

Two orderings survive the parallelism:

- The E2E baseline ends before the first Q2 injection runs. A red suite answers every injection
  with the same exit 1, so Q2 reads yes without evidence.
- A red baseline stops the loop, and the round's G1 and G3 findings are discarded. The report names
  the failing command with its output.

## The loop

1. Fix the scope, the base branch, and the gate commands. Record `git rev-parse HEAD` and the diff
   stat.
2. Send every gate command as a background job, in the same message as the first review calls. G1
   and G3 read no command output, so their passes start before the jobs end. Record each exit code
   when its job ends.
3. Review the scope against all three gates at once, as the section above describes. Read
   `references/gate-findings.md` for the review pass and the finding record.
4. A red baseline stops the loop, and no Q2 injection runs on it.
5. No open finding: write the report from `references/report.md` and stop.
6. One or more findings: spawn the fixer once, with the brief in `references/fixer-brief.md`.
7. Review the new diff from scratch. The fixer's account of its own work is not a review.
8. Send the next round to the same child with `agent_steer`. A second scope takes a second child.
9. Record the round on the todo board: the number, the count per gate, and each finding with its
   `Breaks`, `Evidence`, `Repair`, and state. That record is how the next session reads the loop.
10. Stop at the first of two events: a round returns zero open findings, or one finding survives two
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
- No gate pass waits for another gate's pass. A pass that blocks on another gate is a defect in the
  review, not a dependency.