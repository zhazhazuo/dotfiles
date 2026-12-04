---
name: handoff
description: Use when handing an approved plan to another capable agent as a markdown file, so that it can start from a cold context with the judgement left to it.
disable-model-invocation: true
---

# Handoff prompt

A handoff prompt is a markdown file that carries an approved plan into another agent's context. The
reader starts cold. The file gives it the decision, the ground truth, and the measure of done. The
file leaves the design to the reader.

The reader is a peer with your abilities. Do not write a supervision frame around it.

## Write the file

1. Read the plan and take the outcome, the settled decisions, and the measure.
2. Read `references/handoff-shape.md` and fill the seven sections.
3. State each decision with its reason, because the reader did not join the discussion.
4. Give the paths, and the command that shows the current behaviour.
5. Name the measure that ends the work. A stranger runs it without asking.
6. Delete every line on the defensiveness list.
7. Store the file at `.ai-artifacts/handoffs/<topic>.md` in the repository the work touches, unless
   that repository names another place.
8. Run the five checks, then send the path.

## Keep these constraints

- A contract, a name, or a path that other code depends on.
- An environment fact that a command does not show, such as a read-only mount, a proxy, or a
  deadline. State the behaviour it requires, because the reader cannot infer it.
- A house preference that differs from the default.
- A tool or a fixture that already exists.

Delete the rest. A competent peer supplies its own engineering practice. This list is the only one:
the shape reference points here and does not repeat it.

## Leave the judgement

Say once which choices belong to the reader. Then stop. A different design that passes the measure
is a correct answer.

## Draw the boundary

Use this file when the reader holds the design. Use an execution handoff when a coder must follow a
fixed diff with checkpoints and stop rules. That contract is
`~/.agents/skills/subagent-driven-development/references/execution-handoff.md`.
