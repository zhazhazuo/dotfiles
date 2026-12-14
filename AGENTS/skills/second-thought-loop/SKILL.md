---
name: second-thought-loop
description: Use when a plan, decision, document, diagnosis, or set of raw artifacts needs an independent judgement before someone acts on it — write one self-contained brief, spawn a second-thought child at a fresh path, reuse that same child for each revision, and run rounds until the verdict is `stands` or round 10.
disable-model-invocation: true
---

# Second thought loop

The main thread prepares the case. One `second-thought` child judges it. The same child judges
every revision, because it holds the earlier rounds and the objections it made in them. The main
thread runs the falsifier and decides.

The loop stops on two events only: the verdict is `stands`, or round 10 has an answer. A
`stands-with-caveat` verdict does not stop it.

Cost. One reused child pays the brief once. A new child per round pays the whole brief again and
forgets which objections it already raised.

## 1. Choose this loop, or a different one

Use it for a target someone will act on and the caller cannot settle alone: a plan, a decision, a
document, a diagnosis, or a set of recordings.

Use a different type for these: `reviewer` for a code diff, `debugger` for a root cause,
`architect` for a replacement design, `researcher` for a missing fact. Do not use this loop to
re-run the work, and do not use it when one command in the main thread settles the question.

## 2. State the four fields

The type's own contract needs four fields at the top of the task. When one is absent it answers
`needs-input: <the missing part>` and nothing else, because a judgement on a purpose it must guess
is not evidence.

| Field | What it holds |
|---|---|
| `target` | the thing to judge: the text itself, or exact paths |
| `boundary` | what is inside the judgement, and what is outside it |
| `purpose` | what the target must achieve, and for whom |
| `focus` | the named points to judge, most important first |

A brief in this account opened with "Give a second thought on the proposal below. Boundary: a skill
set that writes and maintains repository knowledge bases for arbitrary technology stacks. Purpose:
decide whether ... Focus points: whether the proposal removes the measured gaps, whether each step
earns its cost, the order, what it leaves broken, and what it should drop." It ran 6,907
characters. The median brief in this account ran 2,366 characters, and the shortest ran 445.
Length is not the rule. Every sentence in the brief is a sentence the child must weigh.

Put `focus` in the caller's words, one point per line, in the order that matters.

## 3. Write the brief

Two modes, chosen by where the target lives.

Judging a written case — a plan, proposal, design note, answer, or document. Put the case in the
task. Do not point at a file that holds the same words: the child reads the target you hand it, and
uses `read`, `grep`, `find` and `ls` only to reach that target or to settle a fact the target
asserts about its own repository.

Diagnosing raw artifacts — transcripts, logs, recordings, session dumps. Give exact paths, state
once what shape each artifact has, then ask a numbered question list. Close the list with the
exclusions, in the imperative. One brief in this account ends: "Do not propose fixes. Do not
describe the surrounding system. Report only what the transcripts hold."

Remove from the brief:

- the caller's own verdict, confidence, or expected answer
- the history of how the case reached its present shape, and the options already rejected
- progress narration, plan steps, and the todo list
- an inventory of the repository, or a reading list no focus point needs

Keep in the brief:

- the exact error text, unshortened
- each measurement with its number and its unit
- the path or quote that settles a fact the child would otherwise guess
- the load-bearing constraint, because a judgement made without it is not usable

## 4. Spawn once, at a fresh path

Spawn at `/<topic>-second-thought`, a path with no `/root` prefix. The prefix is not cosmetic:
a `/root/<name>` spawn forks the caller's conversation. A child spawned that way in this account
held the parent's 13 earlier user messages, so the brief competed with a thread it was meant to
replace. A path with no `/root` prefix starts a fresh child whose only context is the brief.

Add one sentence to the task: do not spawn or resume any agent, and change no file. A `second-thought`
definition carries an `allow` list of `read, grep, find, ls`, and that list is inert while
`toolFiltering` is absent from the subagent manager settings, so the child can delegate unless the
task forbids it. One child in this account spawned its own child and returned that narration as its
answer.

Spawn with `wait: false` and end the turn. Completion arrives as a message event.

## 5. Reuse the child for every round

Send the next round with `agent_steer` on the same path. A round follows a change, not an
agreement: send it when the answer named a defect you then changed the target to answer. Do not
send one to confirm a reading, and do not send one for a defect you will record and accept instead.
That accepted defect ends the loop before round 10, and it goes in the final report.
Three rules hold for every round.

Send the whole revised target, not a diff of it. The child judges the text it is handed.

Answer each earlier objection by name. "Revision 3. Every one of your four objections is addressed
below. Check each one by name" ran for eight rounds on one child and kept the loop on one subject.

When the brief was wrong, say so and give the correction in the same steer. A stray path prefix in
round one is read again by every later round.

Do not send "is that fine now". A verdict asked for without a change is a request for agreement, and
the answer carries no evidence.

## 6. Act on the falsifier

The answer is four lines: `verdict`, `objection`, `mechanism`, `falsifier`. The type adds up to
three `others:` lines under them when two further defects each change the outcome, one line per
focus point, and the `objection` field holds only the one that matters most. The verdict is the
child's reading of the target. Each falsifier is the caller's work, `others:` included.

Run the falsifier in the main thread. Record the command and its outcome. Where the answer states a
fact about the repository, check that fact before acting on it. One diagnosis in this account named
a prompt block that the run never sent; the main thread proved it by grepping the artifacts for the
block, and the run that followed refuted the earlier conclusion.

Stop at the first of these two conditions:

- the verdict is `stands`
- round 10 has an answer

`stands-with-caveat` continues the loop. The caveat names a condition the target must meet, and the
next revision meets it. `does-not-stand` continues the loop too: the objection is the next
revision's work.

Count the rounds in the steer text. The answer to the first task is round 1, and each revision
takes the next number.

A repeated objection does not stop the loop. It shows that the last revision did not answer that
objection. Send the next round only with a change that answers it another way, and name the earlier
round that raised it.

At round 10, stop and report these to the human: the last verdict, the surviving objection, the
caveat condition when the verdict carried one, every falsifier result, and the number of rounds.
Do not send round 11. The caveat condition stays in the report when it sits outside the caller's
control, because the human decides what to do with it. A loop that ended earlier because the caller
accepted an objection reports that objection and the verdict that named it.

Record each round on the todo board: the round number, the verdict, the objection, each `others:`
line, and each falsifier result. That record is how a repeated objection becomes visible, and it is
what the next session reads.

The human decides what to do with the evidence. A `stands` verdict does not authorise a change, and a
`does-not-stand` verdict does not cancel one.

## 7. Recoveries

| What came back | What to do |
|---|---|
| narration about tooling, or a report that a child is running | steer: "No judgement. Answer in the four fields. Spawn nothing, change nothing." |
| `needs-input: <field>` | supply the missing field in the next steer. Do not judge the target yourself. |
| a fix, a rewrite, or a replacement design | the answer left the boundary. Restate the boundary and ask again for the four fields. |
| `mechanism` names the symptom, not the cause | ask for one sentence that names the cause and how it produces the wrong outcome. |
| `stands-with-caveat` on several rounds | the loop continues. The caveat is the next revision's work, and it is the last line of the round-10 report. |
| `stands` on every round | read the `objection` line. An empty or invented objection means that round carried no case, and `stands` is the only early exit from the loop. |

## 8. What the agent monitor shows

The agent monitor marks a run that spawns a `second-thought` child, or steers a path that ends in
`-second-thought`, as a wait. The finish of that run shows an idle dot and asks the human for
nothing. The last run of a loop makes no such call, so its finish asks for a review.

That classification rests on the rule in sections 4 and 5: end the turn after a spawn or a steer.
A run that spawns the child and finishes the loop in the same run shows no ready state.

Rex still receives pi's `done` report at the end of every round, and its tab marks the pane as
finished. That is outside the monitor.