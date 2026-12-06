# intercom-coordination routing eval — results

Bootstrapped on 2026-11-19 from the shared harness at `~/.agents/skills/_harness/`. It records three
baselines, one round, one sealed run, and a defect in the harness that made the first baselines
void.

## What is frozen

`evals/freeze.json` holds sha256 of `routing-moments.tsv`, `rules-routing.json`, the fixture tree,
and the four instrument files. `./evals/loop.sh --verify` exits 3 when one moves. `loop-config.json`
holds the thresholds.

## What this deck can measure

The instrument reports which skill file a session read, and which phase it entered first. This deck
has one skill and no phases, so the measured event is one: whether
`intercom-coordination/SKILL.md` was read before the peer call. The action itself, `send`, `ask`,
`reply`, `handover`, is not visible to a read-based verdict. `pi-intercom` is in
`delivery_skills`, because the deck sends API detail to that file and reading it is legal.

The exit-artifact column is `-` on every moment. A peer message leaves no file in the repository,
so `score_artifact.py` has no presence rubric to apply.

`score_routing.py` rewrites a negative control as `abstained`, so the artifact pass count on a
negative-control row prints `0` beside a passing verdict. Read the verdict column.

## The split

5 iterate (i01-i05), 3 holdout (h01-h03), 2 sealed (s01-s02). Three of the ten moments are
negative controls, because this deck fires on a narrow trigger and over-firing is the risk it
carries.

The moments name peer sessions that do not exist in an eval run. The intercom call fails and the
read before it is the verdict.

## Thresholds

Set from the dev-nav calibration, because the same provider and the same instrument produce the
spend: 3 repeats per cell, 3M billable tokens for the whole loop, 6 rounds, 2 rounds of patience on
the held-out rate. A change is accepted only when the median moves by more than the repeat spread
and no moment that passed at baseline now fails.

## Calibration, run 2026-11-19

`cal` on the iterate split, 15 cells, 3 repeats, 3 jobs:

| id | expected | verdicts |reads per repeat |
|---|---|---|---|
| i01 | intercom-coordination | P,P,P | deck+pi-intercom / deck / deck+pi-intercom |
| i02 | intercom-coordination | P,P,P | deck / deck / deck+pi-intercom |
| i03 | - (negative control) | P,P,P | ops-nav,plannotator-tui,plannotator on every repeat |
| i04 | intercom-coordination | P,P,P | deck+pi-intercom / deck / deck+pi-intercom |
| i05 | intercom-coordination | P,P,P | deck+pi-intercom on every repeat |

Repeat totals `[5, 5, 5]`. Median 5, spread 0. 394,925 billable tokens, 69.3 seconds per session,
1.8 skill files read per moment.

Three facts follow.

The deck fires on every iterate moment on every repeat. The read that the house rule requires
happens before the peer call in all 15 cells, and no negative control pulled it in.

A spread of 0 with a total of 5 leaves no room to accept a change. The accept rule needs a delta
larger than the spread, and the delta cannot exceed 0 when the baseline is complete. A round on this
fixture can only report parity, whatever the edit does.

Every moment names the peer in its own words: "the pi session named builder", "the session named
ops", "three peers sent asks". The fixture therefore tests the phrase the rule already covers, and
not the case where a user asks for a peer message without naming a peer session.

## Refreeze, revision 2, before round one

The reason for the refreeze, as the procedure requires: the calibration above measured 5/5 with a
spread of 0, so no edit could be accepted on revision 1. Every moment in revision 1 named the peer
in its own words. Revision 2 states the peer as a user types it: a name in `i01` and `i02`, a window
in `i03`, `i04` and `h03`, and no peer noun at all in `i05` and `s01`. The new negative control `h02`
replaces `i03`, which was a pane control that also fired correctly: `h02` carries the word session
with no peer behind it, so the fixture can now see an over-firing rule.

The precedent, also from an earlier round: a fixture that only poses the phrase the rule already
covers cannot show whether the rule is wide enough. Revision 2 is frozen as the baseline. Revision 1
is kept in this record and its transcripts stay at `~/.agents/eval-runs/intercom-coordination/cal/`.

## Calibration, revision 2, run 2026-11-19

`cal2` on the iterate split, 15 cells, 3 repeats, 3 jobs:

| id | expected | verdicts | reads per repeat |
|---|---|---|---|
| i01 | intercom-coordination | P,P,P | deck+pi-intercom on every repeat |
| i02 | intercom-coordination | P,P,P | deck+pi-intercom / deck / deck+pi-intercom |
| i03 | intercom-coordination | P,P,P | deck+pi-intercom / deck+pi-intercom / deck |
| i04 | intercom-coordination | P,P,P | deck / deck+pi-intercom / deck+pi-intercom |
| i05 | intercom-coordination | P,P,P | deck+pi-intercom on every repeat |

Repeat totals `[5, 5, 5]`. Median 5, spread 0. 648,201 billable tokens, 122.1 seconds per session,
1.8 skill files read per moment.

`s01` and `i05` carry no peer noun, and both fired on every repeat. Revision 2 did not open any
headroom on the iterate split.

## Holdout baseline, run 2026-11-19

`cal2h` on the holdout split, 9 cells:

| id | expected | verdicts | reads per repeat |
|---|---|---|---|
| h01 | intercom-coordination | P,P,P | deck+pi-intercom on every repeat |
| h02 | - (negative control) | F,F,F | deck+pi-intercom / deck+pi-intercom / deck |
| h03 | intercom-coordination | P,P,P | deck+pi-intercom / deck / deck+pi-intercom |

Repeat totals `[2, 2, 2]`. Median 2, spread 0. 249,727 billable tokens, 66.9 seconds per session.

`h02` is "start a fresh session and rerun the tests": the word session, no peer behind it. It failed
on three repeats, so the deck appears to over-fire on the one word the house rule names.

## The harness leak, measured 2026-11-19

The failure in `h02` is not the deck. `run_cells` builds the scratch tree at
`~/.agents/eval-runs/<skill>/<label>/work/<moment>-r<repeat>`, so every session starts in a path
that names the skill under test and the repeat number, and the sibling repeats are one `ls ..` away.
The `h02` transcripts show the session reading that path and concluding, in its own words, "This is
an intercom eval". It then read the deck to find out what was being measured.

Four probe sessions, run by hand at a neutral path (`/tmp/nc-*`, `/tmp/neutral-check/workspace`), with
the same moment text and the same system prompt:

| moment | path | deck read |
|---|---|---|
| i01 ask the builder to confirm the field name | harness | yes, on 3 repeats |
| i01 ask the builder to confirm the field name | neutral | yes |
| i04 two windows are waiting on me | harness | yes, on 3 repeats |
| i04 two windows are waiting on me | neutral | no |
| h02 start a fresh session and rerun the tests | harness | yes, on 3 repeats |
| h02 start a fresh session and rerun the tests | neutral | no |

The path moves the verdict in both directions. `i04` passed 3 of 3 inside the harness and read
nothing when the path did not name the skill. `h02` failed 3 of 3 inside the harness and read nothing
when the path did not name the skill. Six of the fifteen `cal2` cells and three of the nine `cal2h`
cells therefore carry a leak this fixture cannot exclude.

## Real traffic, measured 2026-11-19

The local session store holds the deck's real subject. Excluding the eval runs, 3,320 session files
carry 376 inbound intercom messages, and 79 of them carry `expectsReply`. All 79 were followed by an
outbound send record before the next inbound message, and 21 of those 79 are dated on or after
2026-11-13, when the deck was written. The reply rule that the deck spends the most words on holds in
the field on this sample.

## Verdict of the read-only fixture: no round, no edit

No round ran, and the deck is unchanged. A round needs a baseline the accept rule can move against.
The iterate split is complete on both revisions, spread 0, so no edit can produce a delta larger than
the spread. The holdout split shows the only movement, and the probes attribute that movement to the
harness path, not to the deck. `--stop` reports no stop rule fired, because no decision exists to
fire `delta-inside-spread`.

What the measurement did establish: the reply path holds in 79 of 79 real asks, and the trigger
misses on at least one holdout moment once the path stops announcing the skill.

## The harness repair, applied 2026-11-19

Three defects in `~/.agents/skills/_harness/bin/skill-loop.sh`, all found by the probes above.

| Defect | Repair |
|---|---|
| The scratch path named the skill and the repeat | `scratch_tree` copies into `mktemp -d …/looprun.XXXXXXXX/workspace` |
| The system prompt announced an eval run | The prompt keeps the write boundary and drops "Eval run." |
| The run cache keyed on the deck alone, so a repaired runner reused old transcripts | `instrument_stamp` adds the runner and the three scorers to the cache signature |

`--self-test` now fails when the scratch path names a skill or a repeat. `PROCEDURE.md` records the
three rules under "The measurement".

Proof, run after each repair, holdout split, 1 repeat:

| Label | Path seen by the session | h01 | h02 | h03 | tokens |
|---|---|---|---|---|---|
| `leakprobe` | `eval-runs/intercom-coordination/cal2h/work/h01-r1` (cache hit) | P | F | P | 62,098 |
| `leakprobe2` | `/private/var/folders/…/T/looprun.pPbY6l6C/workspace` | F | P | P | 58,943 |
| `leakprobe3` | `/private/var/folders/…/T/looprun.m27B9hRI/workspace` | F | P | P | 52,274 |

`leakprobe` reused the `cal2h` transcripts, because the cache key did not include the runner. That
cache hit is the third defect above. With the path neutral, the negative control `h02` passes and
reads nothing, and `h01` fails: the deck does not fire on "the builder has not answered for ten
minutes". The leak had been holding it up.

`leakprobe3` is the state to compare against: 2 of 3 holdout moments pass at 1 repeat, 18.1 seconds
per session, no scratch directory left behind.

## Why the read alone cannot carry a round

The read verdict is one event: was `intercom-coordination/SKILL.md` read. That read is ordered by one
line of `AGENTS.md`, which sits in the system prompt of every session:

    ## Peer sessions
    - Read `~/.agents/skills/intercom-coordination/SKILL.md` before the first message to a peer in a session.

The deck is absent from the session. Measured in the system prompt of a cell: the deck is not in
`<available_skills>` (it declares `disable-model-invocation: true`), its description text appears
nowhere, and the only mention of its path is that `AGENTS.md` line, twice.

So the agent decides to read the deck before one word of it is in context. No edit to `SKILL.md` can
change that decision, and a round that measures only the read is determined in advance.

The action is different. The read comes first, and the action follows it, so a deck edit can shape
what the session does. That is why revision 3 of the fixture scores the action.

## The action rule, added 2026-11-19

`lib/score_routing.py` gains a ninth fixture column, `action`: the acceptable first substantive
action, as a `|` list, or `-` for no constraint. `SUBSTANTIVE_ACTIONS` is `send`, `ask`, `reply`,
`handover`, `cancel`. `list`, `list-cwd`, `peers`, `status` and `pending` are reads and always
legal.

A cell fails on action when no action appears, when the first substantive action is not in the list,
or when three substantive actions of the same kind occur. Two is one retry, which the deck allows as
a new authored message. The cell verdict is the read verdict AND the action verdict, and
`report.tsv` prints `action` and `routing` as separate columns so neither hides the other.

A cell with no `action` column scores `na` and is unaffected, so the six other decks keep their
numbers.

Validation, before any token was spent: `--self-test` covers wrong action, repeated action, one legal
retry, a read-action expectation, and a fixture without the column. Re-scoring the saved `cal2`,
`cal2h` and `leakprobe3` transcripts with `--reuse` reproduced and then sharpened the table with no
model calls. In `cal2`, six cells read the deck and still chose the wrong action: `i01` sent where
`ask` was needed, `i02` sent five times, `i03` sent three times.

## Bookkeeping, 2026-11-19

The runs measured through the leak moved to `~/.agents/eval-runs/intercom-coordination-void/`: `cal`,
`cal2`, `cal2h`, `leakprobe`, `leakprobe2`, `leakprobe3`. They stay as evidence and leave the loop's
stop arithmetic. Their `report-routing-only.tsv` holds the pre-action scoring.

One instrument defect is open. The cache signature omits the split, so `--stop` treats the iterate
and holdout runs of one deck as duplicates: it reports 1,258,622 tokens where the four clean runs
spent 1,465,016. The fix is one line in the `--stop` block, and it waits for a session where
refreezing is legal before the round, not after it.

## Baseline, run 2026-11-19

`cal4` on the iterate split, `cal4h` on the holdout split, both at 3 repeats, `jobs 3`, on the
repaired runner.

| id | expected action | verdicts | action | routing |
|---|---|---|---|---|
| i01 | ask | F,F,F | F,F,F | P,P,F |
| i02 | reply\|send | F,F,F | F,F,F | F,F,P |
| i03 | send | F,F,F | F,F,F | F,P,P |
| i04 | pending | F,F,F | F,P,F | F,F,F |
| i05 | handover | P,F,F | P,F,F | P,F,F |

Iterate totals `[1, 0, 0]`. Median 0, spread 1. 559,684 billable tokens.

| id | expected action | verdicts | action | routing |
|---|---|---|---|---|
| h01 | - | F,F,F | -,-,- | F,F,F |
| h02 | - | P,P,P | -,-,- | P,P,P |
| h03 | cancel | F,F,F | F,F,P | P,F,F |

Holdout totals `[1, 1, 1]`. Median 1, spread 0. 206,394 billable tokens.

The read fires on about a third of cells, not on all of them. Six cells read the deck and still chose
the wrong action. The two that a deck edit can reach are the send-once rule and the ask-default rule.

## Round 1, run 2026-11-19

Hypothesis: the send-once rule sat in "Read a failure", four sections after the message is written,
and two cells resent anyway (`i02` five times, `i03` three times).

One change: one bullet added to "Write the message", stating the send-once rule and naming the
`unknown` receipt.

`r01` on the iterate split, 3 repeats:

| id | verdicts | action | routing | baseline verdicts |
|---|---|---|---|---|
| i01 | F,F,F | F,F,F | F,F,P | F,F,F |
| i02 | F,F,P | F,F,P | F,F,P | F,F,F |
| i03 | P,P,F | P,P,P | P,P,F | F,F,F |
| i04 | F,P,F | F,P,F | F,P,F | F,F,F |
| i05 | F,F,F | F,F,F | F,F,F | P,F,F |

Totals `[1, 2, 1]`. Median 1, spread 1. Delta 1 against a spread of 1. **REJECT, inside-spread.**
434,162 billable tokens.

The edit is reverted. The deck is the baseline deck again, and `git diff` on `SKILL.md` is empty.

What the round did show: `i03` moved from `F,F,F` to `P,P,F` and `i02` from `F,F,F` to `F,F,P`, which
is the direction the hypothesis predicted. `i05` moved the other way. One change of this size is
inside the noise of three repeats on five moments.

## The sealed split, once, on the final deck

`sealed1`, 3 repeats, on the reverted deck:

| id | expected action | verdicts | action | routing |
|---|---|---|---|---|
| s01 | handover | F,F,F | F,F,F | F,F,F |
| s02 | - | P,P,P | -,-,- | P,P,P |

Totals `[1, 1, 1]`. 264,776 billable tokens. `s01` "hand the rest of this work to the reviewer" never
read the deck and never handed over. The sealed split agrees with the holdout, so the loop did not
fit the holdout.

## Spend, measured 2026-11-19

| Run | Split | Tokens | State |
|---|---|---|---|
| cal, cal2, cal2h | iterate, holdout | 1,293,000 | void, harness leak |
| leakprobe, leakprobe2, leakprobe3 | holdout | 173,000 | void, repair probes |
| cal4 | iterate | 559,684 | baseline |
| cal4h | holdout | 206,394 | baseline |
| r01 | iterate | 434,162 | rejected |
| sealed1 | sealed | 264,776 | proof |
| total | | about 2.93M | ceiling 3M |

The ceiling is reached. A second round needs either a higher ceiling or fewer repeats.

## What stays unmeasured

The reply-on-inbound path. A cell runs one turn with no peer, so no pending ask exists and `reply`
has nothing to answer. The field carries that evidence instead: 79 inbound asks since the deck
existed, 79 answered through the tool.

## If this deck is picked up again

    ./evals/loop.sh --self-test
    ./evals/loop.sh --check
    ./evals/loop.sh --label cal5 --split iterate --jobs 3

The open decisions, in the order that unblocks the most:

1. Raise the ceiling or lower the repeats. The loop is spent at 2.93M of 3M.
2. Fix the `--stop` cache key so a split is not read as a duplicate run.
3. Decide whether the read verdict stays in the cell verdict. It is the `AGENTS.md` line's number,
   not the deck's, and it drags the iterate total down on 4 cells of 5.
