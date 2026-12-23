---
name: worktree-dev-setup
description: Create, set up, run and remove git worktrees for local development. Use when starting a feature in its own worktree, when a worktree is missing dependencies, .env files or an SST stage, when Docker containers or dev server ports clash between worktrees, or when cleaning a worktree up.
---

# Worktree dev setup

## Create

1. Use the repo's own worktree script if it has one (check `package.json` scripts and `AGENTS.md`), then skip to **Run**.
2. Otherwise use your harness's worktree tool, or:

   ```sh
   git fetch origin
   git worktree add --no-track -b <branch> ../<repo>-<branch, slashes as dashes> origin/<default branch>
   ```

3. From inside the worktree, run `scripts/setup.sh` from this skill's directory. It does the following, and is safe to re-run:
   - links gitignored `.env` files from the main checkout
   - copies the SST stage
   - installs JavaScript dependencies
   - prints an `ACTION:` line if Docker Compose needs a project name. Follow it, or Compose starts a second, empty database.

Install dependencies for other languages yourself. Generated files such as route trees may not exist until the first dev run or build, so typecheck can fail before then.

## Run

Worktrees usually share the dev server port, dev database and cloud dev stage, so only one dev server per repo can run at a time. Prefer tests, typecheck and builds when they are enough.

Before starting a dev server, see who holds its port:

```sh
lsof -nP -iTCP:<port> -sTCP:LISTEN
lsof -a -p <pid> -d cwd
```

If another worktree holds it:

- Don't test against it, because it serves that worktree's code.
- Don't stop it unless you started it.
- Don't switch ports. Auth origins, OAuth callbacks and webhooks are usually tied to the original port.
- Finish what you can without it, then ask the user.

Stop your own dev server when you are done.

## Shared state

- **Database**: a migration run from one worktree affects all of them. Ask before running one that drops or rewrites data.
- **SST**: `sst dev` deploys this branch's infrastructure to the shared stage and can remove resources the branch doesn't define. Bring the branch up to date with the default branch first. Never run `sst remove` from a worktree, because it deletes the shared stage.

## Remove

Remove only worktrees you created, once their work is merged and `git status` is clean:

```sh
git worktree remove <path>
git branch -d <branch>
```

`git branch -d` can refuse a merged branch when the local default branch is behind. Use `-D` only if `git merge-base --is-ancestor <branch> origin/<default branch>` succeeds after a fetch, or the user agrees. Don't use `--force` without asking. Don't run `docker compose down -v`, because it deletes the shared database.
