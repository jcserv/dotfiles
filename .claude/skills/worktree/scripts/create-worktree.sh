#!/usr/bin/env bash
# Create a git worktree for <branch> and install deps for whatever project
# lives at the worktree root.
set -euo pipefail

branch="${1:-}"
if [[ -z "$branch" ]]; then
  echo "usage: create-worktree.sh <branch> [start-point]" >&2
  exit 1
fi
start_point="${2:-}"

repo_root="$(git rev-parse --show-toplevel 2>/dev/null)" || {
  echo "error: not inside a git repository" >&2
  exit 1
}

# The first entry of `git worktree list` is always the main checkout, even
# when this script runs from inside another worktree.
main_root="$(git -C "$repo_root" worktree list --porcelain | sed -n '1s/^worktree //p')"
repo_name="$(basename "$main_root")"
common_dir="$(git -C "$main_root" rev-parse --path-format=absolute --git-common-dir)"

root="$(git -C "$main_root" config --type=path --get worktree.root || true)"
if [[ -z "$root" ]]; then
  root="$(dirname "$main_root")/worktrees/$repo_name"
elif [[ "$root" != /* ]]; then
  root="$main_root/$root"
fi

worktree_path="$root/$branch"

if [[ -e "$worktree_path" ]]; then
  echo "error: $worktree_path already exists" >&2
  exit 1
fi

case "$root/" in
  "$main_root/"*)
    rel="${root#"$main_root/"}"
    exclude="$common_dir/info/exclude"
    mkdir -p "$(dirname "$exclude")"
    grep -qxF "/$rel/" "$exclude" 2>/dev/null || echo "/$rel/" >> "$exclude"
    ;;
esac

mkdir -p "$(dirname "$worktree_path")"

has_ref() {
  git -C "$main_root" rev-parse --verify --quiet "$1" >/dev/null
}

default_base() {
  local ref
  if ref="$(git -C "$main_root" symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null)"; then
    printf '%s' "$ref"
    return
  fi
  for ref in origin/main origin/master; do
    if has_ref "refs/remotes/$ref"; then
      printf '%s' "$ref"
      return
    fi
  done
  printf 'HEAD'
}

if has_ref "refs/heads/$branch"; then
  echo "==> checking out existing local branch '$branch'"
  git -C "$main_root" worktree add "$worktree_path" "$branch"
elif [[ -z "$start_point" ]] && { has_ref "refs/remotes/origin/$branch" || git -C "$main_root" ls-remote --exit-code --heads origin "$branch" >/dev/null 2>&1; }; then
  echo "==> tracking existing remote branch 'origin/$branch'"
  has_ref "refs/remotes/origin/$branch" || git -C "$main_root" fetch origin "$branch"
  git -C "$main_root" worktree add --track -b "$branch" "$worktree_path" "origin/$branch"
else
  base="${start_point:-$(default_base)}"
  echo "==> creating new branch '$branch' from $base"
  git -C "$main_root" worktree add --no-track -b "$branch" "$worktree_path" "$base"
fi

if [[ -f "$worktree_path/.gitmodules" ]]; then
  echo "==> initializing submodules"
  git -C "$worktree_path" submodule update --init --recursive
fi

installed=0
install() {
  echo "==> $*"
  (cd "$worktree_path" && "$@")
  installed=1
}

# JS/TS package managers: pnpm/bun/yarn take priority over npm since a stale
# package-lock.json can sit alongside them.
if [[ -f "$worktree_path/pnpm-lock.yaml" ]]; then
  install pnpm install
elif [[ -f "$worktree_path/bun.lockb" || -f "$worktree_path/bun.lock" ]]; then
  install bun install
elif [[ -f "$worktree_path/yarn.lock" ]]; then
  install yarn install
elif [[ -f "$worktree_path/package-lock.json" ]]; then
  install npm ci
elif [[ -f "$worktree_path/package.json" ]]; then
  install npm install
fi

# Python
if [[ -f "$worktree_path/uv.lock" ]]; then
  install uv sync
elif [[ -f "$worktree_path/Pipfile" ]]; then
  install pipenv install
elif [[ -f "$worktree_path/pyproject.toml" ]]; then
  install uv sync
elif [[ -f "$worktree_path/requirements.txt" ]]; then
  install pip install -r requirements.txt
fi

# Other ecosystems
if [[ -f "$worktree_path/Gemfile" ]]; then
  install bundle install
fi
if [[ -f "$worktree_path/go.mod" ]]; then
  install go mod download
fi
if [[ -f "$worktree_path/Cargo.toml" ]]; then
  install cargo fetch
fi
if [[ -f "$worktree_path/composer.json" ]]; then
  install composer install
fi

if [[ "$installed" -eq 0 ]]; then
  echo "==> no recognized dependency manifest at repo root, skipping install"
fi

echo "==> worktree ready: $worktree_path (branch '$branch')"
