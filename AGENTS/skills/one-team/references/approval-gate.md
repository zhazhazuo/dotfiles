# The approval gate

`action=spawn` asks the human before it creates anything, and `action=close` asks before it closes
a tab. One spawn, one question.

## The question

The dialog states the goal, the tab label, the Rex session (existing or new), the builder name,
the project directory and the reason. The `reason` parameter is the text the human reads, so state
in it why a peer session is needed.

## A refusal

A refusal creates nothing: no tab, no pi process and no builder. Report the refusal and stop that
goal.

## What to record

Record the goal slug, the tab label, the session name, the tab id, the pane id and the send
receipt. A report to the human names those values.
