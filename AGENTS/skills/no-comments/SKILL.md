---
name: no-comments
description: Use when a diff or the named files carry narration comments, stale banners, commented-out code, or suppressions, and each comment must be deleted or defend a constraint the code cannot state.
disable-model-invocation: true
---

# No comments

Every comment must state something the code cannot: a foreign constraint, a public contract, or a
tool directive. Everything else goes, and the code that needed the words gets a reshape.

## Scope

Use the caller's files or diff. Otherwise use the working-tree diff against the base branch, default
`main`.

## Steps

1. Spawn one `comment-sicko` child with `agent_spawn`, type `comment-sicko`, path
   `/root/comments/<target>`, and `wait: false`. The task names the scope, the base branch, and nothing else: that
   agent holds its own rules. End the turn. Collect its report with `agent_output` after the completion event.
2. Judge the report with `references/acceptance.md`. Reject application-code edits, scope escapes,
   wrong exception claims, and flags that treat deliberate code as guilty. Audit the suppressions
   the child missed: a correctness or safety suppression is a `MUST KILL`. Trace an `IMPORTANT` or
   `do not remove` claim before accepting it. An ambiguous kill stays. A keep that is refuted or
   still ambiguous is deleted. Rerun one rejected report with the failure named, and reject a second
   with the failure reported open.
3. Fix a trivial accepted flag directly: delete a dead path, drop a parameter, call the real API.
   When a fix needs a shape, spawn the `architect` type once with `wait: false` for the accepted set and its
   surrounding code. End the turn, then stop at its sketch after the completion event.
4. Implement the smallest root-cause fix in scope. The root cause is the first place the system did
   what it should not do, not the place the symptom appeared. Do not guard a state that should never
   exist, and do not bolt on symptom guards. A constraint the change cannot reach stays out of
   scope: land the smallest in-scope fix and report the rest open.
5. A comment that says `do not remove`, `do not change wording`, or `talk to X before changing`
   stays only with proof the constraint is real and outside our control. Then offer the cheapest
   in-scope encoding: a type, a runtime check, a test, or a CI lint. Ask with `ask_user_question` and
   wait for the answer. Approved: encode it, then delete the comment. Refused: delete the comment,
   report the constraint open, and sketch the out-of-scope work.
6. Report the deletions, the restored comments, the reruns, the architect sketch, the fixes, the
   encoding offers and their answers, and the open work.

## Constraints

- The child reports and never edits. Every change is yours, in the parent session.
- One `comment-sicko` pass per scope. A second opinion needs a reason the report names.
- A comment that survives keeps its exact words. Rewording a constraint comment loses the constraint.
