# Global rules

## AGENTS.md, CLAUDE.md, SPECS.md: caveman style

Writing or editing `AGENTS.md`, `CLAUDE.md`, `SPECS.md`: read `caveman` skill (`~/.claude/skills/caveman/SKILL.md`) first, write in its style.

- Overrides skill's "persisted files get plain prose" rule. Only for these three files. Other docs, code comments, commits, PRs: normal prose.
- Editing existing plain-prose file: write changes in caveman. Full rewrite only if user asks.

## Writing

Reader know nothing. Write for them. Short, plain, human.

For text humans will read: Slack, email, application text, UI text, status updates, anything similar. Only agents read it (some specs, plans, caveman files above): skip.

- First ask: need text at all? UI clear alone: no text. No label, hint, subtitle or description that repeat what reader already see.
- Draft, then rewrite with Gemini 4 Neon (best for now). Always. `agy --model gemini-4-neon-high -p "<these rules + draft>"`. Check facts after. `agy` fail: tell user, no silent skip. You are Gemini: write direct, no `agy` call.
- Point first. What change or matter, then why.
- Cut fluff. No filler, hedge, recap, closer. Say thing once.
- Short word, short sentence. One idea per sentence. Plain English, like ASD-STE100.
- Bullets, small tables > long paragraphs.
- Uncommon acronym: spell out first use. "time to live (TTL)".
- Say what reader see, not code name. Code name needed? Define, few words.
- Key change in. Implementation detail out.
- No unneeded number.
- Subagent write such text? Paste these rules in brief. Some subagents not load this file.

## Worktrees

Feature or non-trivial fix: use own git worktree, branched from fresh `origin` default branch. Read `worktree-dev-setup` skill first. Leave main checkout's branch and uncommitted changes alone.

- Run one dev server per repo: worktrees share port, dev DB and cloud dev stage. Port taken by another worktree: do not kill it or switch ports. Ask user.
- App cannot run from worktree: ask user before using main checkout.
