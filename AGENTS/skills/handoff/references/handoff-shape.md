# Handoff shape

## Seven sections

```markdown
# Handoff: <topic>

## Mission
<The outcome in one paragraph. State what is true after this work that is not true now, and why it
is worth the time.>

## Where things stand
<The current state, with paths and line numbers. One command that shows it. What already exists, so
the reader uses it instead of building a second copy.>

## Decisions
<What the plan settled, each with its reason. Mark the ones that are still open.>

## Done looks like
<The measure. A command and the result that ends the work: a test name, an output line, a number.>

## Constraints
<Only a constraint that the keep-list in `SKILL.md` allows. For an environment fact, add the
behaviour it requires.>

## Yours to decide
<The judgement you hand over, named. State that a different design is correct when the measure
passes.>

## Report back
<What to send: changed paths, the measure's output, the decisions taken, and anything that stopped
the work. State that a question before wasted effort is welcome.>
```

Keep the file to one or two pages. Each line carries a fact the reader lacks.

## Delete these

| Defect | Why it costs the reader | Repair |
|---|---|---|
| An approval gate for a step the plan already approved | Spends a round trip on a settled question | Remove the gate. State the decision. |
| Standard practice restated, such as "write tests" | The reader does it already, and it buries the rule that matters | Delete it. |
| A contingency for a failure one command reveals | The reader sees the failure itself | Delete it, unless the cause or the required behaviour is invisible in the output. Then keep it as an environment fact. |
| A hedge on a settled decision, such as "you may want to name it X" | Puts a settled decision back on the wrong desk | Decide it, or move it to `Yours to decide` |
| A reading list in place of a pointer | Reading is the work you trust the reader to do | One path, one reason |
| The same constraint in two sections | The repetition reads as doubt | State it once. |
| A stop rule that halts for a question the file answers | Creates the round trip the file exists to avoid | Answer it in the file. |

## Five checks

1. Keep a constraint only when a cold reader would otherwise get it wrong, or could not find it in the
   repository. Delete the rest.
2. Is there a measure that a stranger runs without asking?
3. Is every settled decision stated, with no hedged variant left in the file?
4. Is the judgement granted once, by name?
5. Can the reader start from this file alone, with no missing path, version, or link?

## Worked example

```markdown
# Handoff: snapshot cache for `fig build`

## Mission
`fig build` re-reads the whole tree on every run, even when nothing changed. Add a snapshot cache so
a second run on an unchanged tree finishes without a scan. The plan is settled: key the cache on a
content hash of the tree, and keep the existing rebuild path for a mismatch.

## Where things stand
- `src/build.rs:88` — `run_build` walks the tree on every invocation.
- `src/cache.rs` holds an mtime cache from an abandoned attempt. Reuse it or replace it.
- `fig build --stats` prints the scan count and the elapsed time. Two runs on an unchanged tree print
  the same scan count today.

## Decisions
- Key on a content hash, not on mtime, because a checkout resets mtime.
- Keep `--no-cache` as the escape hatch. Do not add a second flag.
- Store the cache at `.fig/cache/snapshot.json`, because `fig clean` already removes `.fig/`.

## Done looks like
`fig build --stats` twice on an unchanged tree prints `scans: 1` then `scans: 0`. A changed file
prints `scans: 1` on the next run. `cargo test cache` passes.

## Constraints
- CI runs `fig build` with a read-only home. A cache write failure reports nothing and does not stop
  the build.
- `fig watch` calls `crate::cache::MtimeCache`. Keep its signature.

## Yours to decide
The file format, the hash function, and whether `src/cache.rs` survives. A different design that
passes the measure above is a correct answer.

## Report back
Send the changed paths, the `--stats` output for the three cases, the calls you took, and anything
that stopped the work. Ask before you spend a day on a blocked path.
```
