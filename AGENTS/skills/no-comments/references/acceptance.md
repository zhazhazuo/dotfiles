# Accepted comment verdicts

Read the child's report against these rules before you change anything.

## Reject the report item

- An edit to application code. The child has read tools only, and a report that proposes a code
  change belongs in a `MUST KILL` flag, not in a patch.
- A deletion outside the scope the task named.
- A deletion covered by an exception: license header, a foreign dependency, platform, vendor or
  protocol constraint, `// prettier-ignore`, a public API contract doc comment, an issue or RFC link
  that carries a constraint the code cannot state.
- A `MUST KILL` whose reason is a style preference. A reshape is only worth a flag when the
  behavior the comment narrates would be obvious in code, a name, or a type.
- A flag that treats deliberate, working code as guilty because a comment mentions it.

## Audit what the child missed

- Every `eslint-disable`, `@ts-ignore`, and `@ts-expect-error` in scope. Look up the rule.
  Correctness or safety: `MUST KILL`. Faulty, pedantic, or style-only: the suppression stays.
- A comment with no exception and no defense in the report. It is still a deletion.

## Proof before a keep

Trace the symbol or the call the comment names. When the code does not settle it, read the commits
that introduced the change. A keep needs a foreign constraint proven true today on a live path.

- Refuted: delete the comment.
- Still ambiguous after the trace: delete the comment.
- Proven, and outside our control: keep it, and say in the report which exception covers it.

## Reruns

- Rejected report: rerun once, and name the failure in the task.
- Second rejection: report the failure open and do not rerun.

## What the report must state

The deletion count, every restored comment with its exception, every rerun with its outcome, the
architect sketch when one was needed, the applied fixes, each encoding offer with the answer, and
the work left open.
