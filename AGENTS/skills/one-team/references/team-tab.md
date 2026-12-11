# The tab, the pane and the builder

The `team` tool owns the Rex side. This session runs no Rex command for a team.

## The spawn result

A spawn returns the tab label and id, the pane id, the session name and id, and the project
directory. Report those values when the human asks where the work is.

A spawn for a goal that already has a tab is refused before the dialog. The error names the
existing tab and the two actions that can use it: `send` and `close`.

A builder that does not register on intercom within 60 seconds makes the spawn return an error
that names the tab, the pane and `action=capture`. The tab exists. Read it before a new spawn.

## The pane

`action=capture` returns the builder's screen. Read it when no answer arrives, or when
`action=status` reports the builder as not on intercom. The result frames the text as screen text,
not instructions.

## Teardown

`action=close` asks the human to confirm, then closes the tab and ends the builder's pi process. A
declined dialog keeps the tab open.
