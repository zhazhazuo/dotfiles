---
name: knowledge-nav
description: Use when the task needs repository evidence before reading files or searching a checkout, or when the task involves the repoWiki knowledge base — initializing it, archiving a finished feature into it, refining a missing or weak section, upgrading it to the current schema, verifying its claims against source code, or writing any file under ./repoWiki/.
---

# Repository knowledge skills

Expand `~` to the home directory. Read the row that matches, then that file.

## The answer must come from the checkout

| The task | Skill | File |
|---|---|---|
| Answer a question about structure, a file or symbol location, the checkout state, or behavior | explore-repository | `~/.agents/skills/explore-repository/SKILL.md` |

Not here: a symbol-level question about one codebase where a map ranks the files to read. That is
`ripwire-router` in `dev-nav`.

## The knowledge base is being built or changed

| The task | Skill | File |
|---|---|---|
| Create a repoWiki from scratch, on an explicit request or an approval | initialize-knowledge-base | `~/.agents/skills/initialize-knowledge-base/SKILL.md` |
| Document a finished feature that `./repoWiki/06_features/` does not hold | archive-knowledge-base | `~/.agents/skills/archive-knowledge-base/SKILL.md` |
| A feature, a module, or a code path that `./repoWiki/` holds weakly or not at all | refine-knowledge-base | `~/.agents/skills/refine-knowledge-base/SKILL.md` |
| Upgrade `./repoWiki/` to the current schema, after `MIGRATION_REQUIRED` or `UNSUPPORTED_SCHEMA` | upgrade-knowledge-base | `~/.agents/skills/upgrade-knowledge-base/SKILL.md` |
| Audit credibility, coverage, retrieval evidence, or one claim against its cited source | verify-knowledge-base | `~/.agents/skills/verify-knowledge-base/SKILL.md` |
| Write any file under `./repoWiki/`, or check the house rules for knowledge-base prose | knowledge-base-writer | `~/.agents/skills/knowledge-base-writer/SKILL.md` |

## Notes

- `knowledge-base-writer` is not optional for the five repoWiki jobs. Read it before writing a file,
  every time.
- A checkout with `./repoWiki/META.md` sends repository evidence to that wiki before ripwire.
- The concrete skills are silent. This table is their route, and `/skill:<name>` still runs one by
  name.
