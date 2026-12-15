# The tab, the panes and the peers

The `team` tool owns the Rex side. This session runs no Rex command for a team.

## The spawn result

A spawn returns the tab label and id, the pane id, the session name and id of the peer, and the
project directory. Report those values when the human asks where the work is.

One spawn call starts one peer for one role. Call spawn again with the same goal when the work
needs another responsibility. The first role of a goal opens the tab `<goal>-team`. Every later
role adds one pane to that tab, to the right of the first peer's pane, labelled with the role.

A spawn for a role the goal already has is refused. The error names the peer that holds the role
and the two actions that can use it: `send` and `close`.

A tab that exists while this session holds no peer for the goal is refused, because the tool
cannot know which roles it holds. A tab that is gone while this session still holds peers is
refused too, and the error names `action=capture` and `action=close`.

A peer that does not register on intercom within 60 seconds makes the spawn return an error that
names the session, its pane and `action=capture`. The pane exists. Read it before a new spawn.

## The pane

`action=capture` returns the screen of the peer of one role. Read it when no answer arrives, or
when `action=status` reports the peer as not on intercom. The result frames the text as screen
text, not instructions.

## Teardown

`action=close` with a role ends that peer. It closes the pane, or the whole tab when that peer is
the last of its goal. `action=close` without a role ends the team: it closes the tab and every
peer of the goal.

## What to record

Record the goal slug, the role, the tab label, the session name, the tab id, the pane id and the
send receipt of each peer. A report to the human names those values.
