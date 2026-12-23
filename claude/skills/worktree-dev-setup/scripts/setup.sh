#!/usr/bin/env bash
# Prepares the current git worktree using its main checkout. Safe to re-run.
set -euo pipefail

root=$(git rev-parse --show-toplevel)
main=$(git worktree list --porcelain | sed -n '1s/^worktree //p')

if [[ "$root" == "$main" ]]; then
  echo "Already in the main checkout, nothing to set up"
  exit 0
fi

# Gitignored env files, at any depth. Linked so they can't drift from the main checkout.
while IFS= read -r source; do
  file=${source#"$main"/}
  target="$root/$file"
  git -C "$main" check-ignore -q "$file" || continue
  [[ -d $(dirname "$target") ]] || continue
  [[ -e "$target" || -L "$target" ]] && continue
  ln -s "$source" "$target"
  echo "Linked $file"
done < <(
  find "$main" \
    -type d ! -path "$main" \( \
      -name node_modules -o -name .git -o -name .claude -o -name target \
      -o -name dist -o -name build -o -name .output -o -name .sst \
      -o -exec test -e '{}/.git' \; \
    \) -prune \
    -o \( -name .env -o -name '.env.*' \) ! -type d -print
)

# SST rewrites these, so copy: a link would write through to the main checkout.
# Without the stage file, `sst dev` can create a whole new stage.
if [[ -f "$root/sst.config.ts" ]]; then
  for file in .sst/stage sst-env.d.ts; do
    [[ -f "$main/$file" && ! -e "$root/$file" ]] || continue
    mkdir -p "$(dirname "$root/$file")"
    cp "$main/$file" "$root/$file"
    echo "Copied $file"
  done
  [[ -f "$root/.sst/stage" ]] || echo "WARNING: no .sst/stage. Ask the user for the stage before running sst."
fi

if [[ -f "$root/package.json" && ! -d "$root/node_modules" ]]; then
  cd "$root"
  if [[ -f bun.lock || -f bun.lockb ]]; then
    bun install --frozen-lockfile
  elif [[ -f pnpm-lock.yaml ]]; then
    pnpm install --frozen-lockfile
  elif [[ -f yarn.lock ]]; then
    yarn install --frozen-lockfile
  elif [[ -f package-lock.json ]]; then
    npm ci
  else
    echo "WARNING: no lockfile found, install dependencies yourself"
  fi
fi

# Compose names the project after its directory, so a worktree would create a second
# stack that clashes on container names and ports, with new empty volumes.
compose_name() {
  (cd "$1" && docker compose config 2>/dev/null | sed -n 's/^name: //p') || true
}

if command -v docker >/dev/null; then
  main_name=$(compose_name "$main")
  if [[ -n "$main_name" && "$main_name" != "$(compose_name "$root")" ]]; then
    echo "ACTION: prefix docker compose and dev commands with COMPOSE_PROJECT_NAME=$main_name"
  fi
fi

echo "Worktree ready: $root"
