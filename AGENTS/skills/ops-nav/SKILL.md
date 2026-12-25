---
name: ops-nav
description: Use when the task involves Confluence pages, plan or code review in a pane, pi-loop evidence, anti-slop oxlint plugins, writing documentation in plain or Simplified Technical English, distilling a working document into a state snapshot, grilling a plan or decision, interviewing the user to settle a plan with selectable option buttons, coordinating pi sessions, Rex panes, running a team of peer pi sessions in Rex tabs, browser automation with the agent_browser tool, preparing or creating a VCN release pull request and resolving its pre-flight codes, integrating a newly installed skill, tool, or extension into the agent setup, or turning a reading list or article URLs into Kindle EPUB books delivered by email.
---

# Ops skills

Expand `~` to the home directory. A section is one kind of errand: a document, a decision, a tool,
a release, or the agent's own files. Read the row that matches, then that file.

## A document must land

| The task | Skill | File |
|---|---|---|
| A Confluence page needs reading, searching, writing, moving, or exporting, with its attachments | confluence | `~/.pi/agent/npm/node_modules/confluence-cli/plugins/confluence/skills/confluence/SKILL.md` |
| Hand a plan, spec, design document, or one of my own replies to the human for annotation in a pane, then read the numbered feedback | plannotator-tui | `~/.agents/skills/plannotator-tui/SKILL.md` |
| Turn a working document into a clean state snapshot before it is handed to another agent or person | distill-context | `~/.agents/skills/distill-context/SKILL.md` |
| Write or rewrite documentation, a README, a runbook, an error message, or a release note in plain technical English, or check text against ASD-STE100 | simple-english | `~/.agents/skills/simple-english/SKILL.md` |
| Strip machine-written prose before another person reads it: staged reveals, verdict headers, forced triads, flat-certainty adverbs | declauding | `~/.agents/skills/declauding/SKILL.md` |
| Restate your last reply in plain language without jargon | bro | `~/.agents/skills/bro/SKILL.md` |
| Turn a reading list or list of article URLs into EPUB books and send them to my Kindle by email | kindle-reading-list | `~/.agents/skills/kindle-reading-list/SKILL.md` |

`simple-english` shortens a sentence that says too much. `declauding` repairs a sentence that performs
instead of states. A document needs both when it is both long and dressed.

## A decision must be settled

| The task | Skill | File |
|---|---|---|
| Stress-test a plan, a decision, or an idea with relentless questions in prose | grilling | `~/.agents/skills/grilling/SKILL.md` |
| The same stress-test, with each round arriving as selectable options | interview-me | `~/.agents/skills/interview-me/SKILL.md` |

Not here: a set of decisions already made, waiting for the human to confirm them. That is
`alignment-quiz` in `dev-nav`.

## A tool, a pane, or a session

| The task | Skill | File |
|---|---|---|
| Arrange panes and tabs, run a command there, read its output, drive a connected terminal app | rex | `~/.agents/skills/rex/SKILL.md` |
| Message, ask, or hand work to another local pi session under one protocol | intercom-coordination | `~/.agents/skills/intercom-coordination/SKILL.md` |
| Run a team of peer pi sessions for one goal, each builder in its own Rex tab under the session "Agents Team" | one-team | `~/.agents/skills/one-team/SKILL.md` |
| Read pi-loop evidence or status, or route a loop refinement | pi-loop | `~/Research/pi-psyduck/skills/pi-loop/SKILL.md` |
| Install, configure, update, or migrate vendored anti-slop Oxlint plugins | install-anti-slop | `~/.agents/skills/install-anti-slop/SKILL.md` |

The house rule for a first message to a peer is `intercom-coordination`, mandated under Peer
sessions in `AGENTS.md`. `pi-intercom` covers the calls themselves.

## A release must go out

| The task | Skill | File |
|---|---|---|
| Prepare or create a VCN release pull request, resolve a pre-flight code such as `NO_COMMITS_AHEAD`, complete the payload from the intake JSON contract | vcn-release | `~/.agents/skills/vcn-release/SKILL.md` |
| Rebuild, sync, package-test, or release the intake-agent payload | intake-release | `~/.agents/skills/intake-release/SKILL.md` |

## The agent's own setup changes

| The task | Skill | File |
|---|---|---|
| Integrate a newly installed skill, tool, or extension; create, split, or retire a navigator; sync `AGENTS.md` | integrate-capability | `~/.agents/skills/integrate-capability/SKILL.md` |

Not here: the geography of the setup itself, which is `agent-nav`.

## Notes

- Large output goes through `codemode`: one script calls the tools, prints a summary, and keeps the
  raw bytes out of the conversation. Use the `bash` tool inside the script for the file system or
  the network.
