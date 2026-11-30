---
name: agent-nav
description: Use when the task changes the agent setup itself rather than a project — adding, routing, silencing, splitting or retiring a skill or navigator, writing a skill file, improving a skill on evidence, changing a subagent type or extension, syncing AGENTS.md, or recording the session work unit under ./.ai-artifacts/progress/.
---

# Agent setup skills

Expand `~` to the home directory. Read the row that matches, then that file.

| The task | Skill | File |
|---|---|---|
| A capability of any kind arrived, or a navigator needs a row: classify it, set its visibility, route it, sync `AGENTS.md` | integrate-capability | `~/.agents/skills/integrate-capability/SKILL.md` |
| Improve an existing skill and prove the change: one frozen round, one edit, a before-and-after number | iterate-skill | `~/.agents/skills/iterate-skill/SKILL.md` |
| Write a skill file from nothing: frontmatter, triggers, disclosure, verification | author-high-quality-skills | `~/.agents/skills/author-high-quality-skills/SKILL.md` |
| Record, update, or archive the session work unit under `./.ai-artifacts/progress/` | progress-tracking | `~/.agents/skills/progress-tracking/SKILL.md` |

The boundary inside this table: `integrate-capability` decides where a capability belongs, and
`author-high-quality-skills` writes the file it lands in. A skill that exists and works badly is
`iterate-skill`.

## Where the setup lives

- Skills: `~/dotfiles/AGENTS/skills/<name>/SKILL.md`, linked into `~/.agents/skills/` by `init.sh`.
- Navigators: registered in the `Skill routing` section of `~/dotfiles/AGENTS/AGENTS.md`.
- Subagent types: `~/dotfiles/pi/subagent-manager/agents/<type>.md` and `settings.json`. They are
  copied, not linked, because the subagent manager refuses a symlinked path.
- Extensions: `~/.pi/agent/extensions/*.ts`, and no single package owns them all. `pi-extensions`
  links eleven, `rtk-extension` links `rtk.ts`, `agent-monitor` links `agent-monitor.ts`, herdr
  writes `herdr-agent-state.ts` on install, and `tokenswitch-provider.ts` links from `~/Work/Tools`
  and is declared by no package. `skill-guard.ts` enforces which package skills stay visible.
- Settings: `~/dotfiles/pi/settings.json` is copied to `~/.pi/agent/`, then a host overlay merges
  over it. Edit the repository copy and run `init.sh`.
- A skill change is measured, not judged: `iterate-skill` and `~/.agents/skills/_harness/`.

## Notes

- Spawning a child agent is `dev-flow-nav`. Panes, documents, and releases are `ops-nav`. This file
  is the agent's own files only.
