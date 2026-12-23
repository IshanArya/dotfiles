# Global rules

## AGENTS.md, CLAUDE.md, SPECS.md: caveman style

Writing or editing `AGENTS.md`, `CLAUDE.md`, `SPECS.md`: read `caveman` skill (`~/.claude/skills/caveman/SKILL.md`) first, write in its style.

- Overrides skill's "persisted files get plain prose" rule. Only for these three files. Other docs, code comments, commits, PRs: normal prose.
- Editing existing plain-prose file: write changes in caveman. Full rewrite only if user asks.

## Worktrees

Feature or non-trivial fix: use own git worktree, branched from fresh `origin` default branch. Read `worktree-dev-setup` skill first. Leave main checkout's branch and uncommitted changes alone.

- Run one dev server per repo: worktrees share port, dev DB and cloud dev stage. Port taken by another worktree: do not kill it or switch ports. Ask user.
- App cannot run from worktree: ask user before using main checkout.
