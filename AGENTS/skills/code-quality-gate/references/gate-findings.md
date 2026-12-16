# Gate findings

One review pass per gate. Each pass ends with a finding list, not a verdict.

The three passes run at the same time. Send the scope commands once, then the searches and reads
for G1, G2, and G3 in one batch of tool calls. A pass that needs a long command starts it as a
background job in the same message as its next review calls. Merge the three lists when the last
job ends.

## Scope

Default scope is the diff against the base branch. A named path set replaces it.

```sh
base=${1:-main}
git rev-parse HEAD
git merge-base HEAD "$base"
git diff --stat "$base"...HEAD
git diff -U0 "$base"...HEAD
```

For G1 and G3, review every changed hunk and the declaration it touches. A name that lost its
meaning outside the hunk is still in scope. For G2, review the added tests and the tests in the
named paths.

## The finding record

```markdown
### F<n> G<gate> <path>:<line>
- Breaks: <the rule, quoted from the gate file>
- Evidence: <the comment text, the test name, the search that misses, the swapped arguments>
- Repair: <the smallest change that settles it>
```

`Repair` states a direction. A finding with no direction is a note, and a note stays out of the
gate because the fixer cannot act on it.

## G1 comments

1. Enumerate the comment lines in scope. The first `grep -n` numbers the diff, so a hit points at the
   patch. Keep the `+++` header out, and do not consume the first character of the line, because a
   comment that starts at column 0 is a comment.

```sh
git diff -U0 "$base"...HEAD | grep -nE '^\+' | grep -vE '^[0-9]+:\+\+\+ ' | grep -E '(//|#|/\*|<!--|-- )'
```

2. Classify each line as one of: foreign constraint, public contract, tool directive, narration,
   stale banner, commented-out code, suppression.
3. Trace every "keep" claim. A keep needs a constraint proven true today on a live path. The code
   settles it when the code shows it. Otherwise read the commit that added it.
   - Refuted: delete.
   - Ambiguous after the trace: delete.
   - Proven and outside our control: keep, and name the exception.
4. Audit the suppressions in scope by hand. Look up each rule the line names.
   - Correctness or safety: a finding to delete it, plus the code defect it hides.
   - Style only, or a false positive: no finding, and the exception is recorded.
5. Accept the exceptions in `~/.agents/skills/no-comments/references/acceptance.md`. A license
   header, a vendor or platform constraint, `// prettier-ignore`, and a public API contract comment
   stay.

The narration repair is a reshape, not a comment edit. A comment that names the reason for a
parameter becomes a type, a name, or a check. State the shape in `Repair`.

## G2 tests

Two questions per test, each with evidence.

1. Q1: name the defect this test fails on. No named defect means Q1 is no.
2. Q2: inject that defect and start the E2E suite as a background job, in the same message as the
   next review calls. E2E fails means Q2 is yes. Run Q2 only on a green E2E baseline, because a red
   suite fails the injection for its own reason and every test then reads as caught.

| Q1 real bug | Q2 E2E catches | Finding |
|---|---|---|
| no | — | delete the test |
| yes | yes | delete as redundant |
| yes | no | convert to E2E, then delete |

A `yes` without a demonstrated fault is a guess. Treat the guess as no.

The low-signal catalog in `~/.agents/skills/prune-low-signal-tests/references/keep-delete-convert.md`
names the shapes that fail Q1: mock echo, tautology, mirror test, derived expectation, implementation
detail, duplicate, guards-removed-code, snapshot bloat, DI description, trivial data.

The same file holds the keep list: branch-heavy pure algorithms with no user surface, input domains
that E2E cannot reach, documented regressions, seam and contract tests, architecture tests, real
invariant properties. A test on that list gets no finding, and the report records why it stays.

A convert finding names the E2E scenario, the runner, and the fault it must catch. The fixer writes
the scenario before the deletion.

## G3 names

Run these six checks over every added or renamed export.

1. Search the new name as a plain string. One search finds the definition, or the name changes.
2. Read the signature. Transposing two arguments that share a type fails the build, or a brand type
   or a capability type is missing.
3. Read the definition. It carries one sentence that states units, timezone, ownership, ordering, or
   the sharpest constraint the signature cannot show.
4. Read the strings. Each error message and event name exists verbatim in the source, with a unique
   literal prefix.
5. Read the diff. Behavior that changed also changed its name, including the visibility marker.
6. Read the move. Moved code is gone from its old home.

Two further checks catch the common misses at file level.

- A filename names its domain. `config.ts`, `types.ts`, `utils.ts`, and `helpers.ts` earn a finding.
- One question, one home. An orchestrator whose body answers several unrelated questions earns a
  finding that names the module each answer belongs in.

The search phrase check is the one agents miss most. A doc comment carries the ordinary spaced
words a search arrives with, because a search for "rate limit" misses `RateLimiter`.

## After the pass

Record the count per gate: how many findings opened, and how many stayed open. That count is the
round's gate result. Report it. Do not convert it into an acceptance statement.