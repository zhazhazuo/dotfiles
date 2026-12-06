# The report

Write `quality-gate-report.md` at the repository root when the loop stops. It is the artifact that
makes the run repeatable.

## Shape

```markdown
# Quality gate report

- Scope: <paths, or the diff against <base>>
- Base: <base branch>, <merge-base sha>
- Head: <sha>
- Rounds: <n>
- Stop reason: <zero open findings | one finding survived two rounds | red baseline>

## Commands

| Command | Round | Exit code |
|---|---|---|
| `<invocation>` | 1 | 0 |

## Rounds

| Round | G1 open | G2 open | G3 open | Closed | Fixer |
|---|---|---|---|---|---|
| 1 | 4 | 2 | 3 | — | spawned |
| 2 | 0 | 1 | 0 | 8 | reused |

## Findings

Each finding enters whole, with the record that opened it.

### F1 G1 `src/queue/retry-policy.ts:42`

- Breaks: <the rule, quoted from the gate file>
- Evidence: <the evidence>
- Repair: <the repair>
- State: deleted, round 2

## Status at the last round

G1 open 0, G2 open 1, G3 open 0. F9 stays open because <reason>.

## Open work

- <finding or constraint the loop did not reach, with its path>
```

## Rules

- One row per round. The counts come from the round's review, not from the fixer's report.
- A finding keeps its id across rounds. A finding that changes shape keeps its id and gains a note.
- A finding enters with Breaks, Evidence, and Repair. An id and a state name no defect, and the next
  session cannot act on it.
- Record the exit code of every gate command. A command that ran once stays in the table for every
  later round.
- The report states counts and open items. It makes no statement about whether the diff is
  acceptable, because that call belongs to the human.
- Keep the file out of a commit that the gate reviews. A report inside the diff is a finding on the
  next round.