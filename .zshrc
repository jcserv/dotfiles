typeset -U path
if [[ "$(uname)" == "Darwin" ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
  export GOROOT="$(brew --prefix golang)/libexec"
fi
export GOPATH=$HOME/go
[[ -z ${GOROOT:-} ]] || path+=("$GOROOT/bin")
path+=("$GOPATH/bin")
if (( $+commands[starship] )); then eval "$(starship init zsh)"; fi
if (( $+commands[zoxide] )); then eval "$(zoxide init zsh)"; fi
if [[ -t 0 && -t 1 && -o zle ]]; then
  if fzf --zsh &>/dev/null; then
    source <(fzf --zsh)
  else
    [[ ! -r /usr/share/doc/fzf/examples/key-bindings.zsh ]] || source /usr/share/doc/fzf/examples/key-bindings.zsh
    [[ ! -r /usr/share/doc/fzf/examples/completion.zsh ]] || source /usr/share/doc/fzf/examples/completion.zsh
  fi
  if (( $+commands[atuin] )); then eval "$(atuin init zsh)"; fi
fi
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh" 
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion" 

export GIT_PROJECTS_WORKDIR=~/Developer/

export FZF_DEFAULT_COMMAND='ag --hidden --ignore .git --ignore node_modules --ignore .DS_Store -l -g ""'

alias gc="git checkout"
alias gpl="git pull"
alias gnb="git checkout -b"
alias cc="claude"
alias gs="git status"
alias gfp="git push --force-with-lease"

if (( $+commands[eza] )); then alias ls="eza --icons --grid --group-directories-first"; fi
if (( $+commands[bat] )); then
  alias cat=bat
elif (( $+commands[batcat] )); then
  alias cat=batcat
fi
if (( $+commands[lazydocker] )); then alias lzd=lazydocker; fi
export UV_PYTHON_PREFERENCE=only-system

# delete local branches whose remote tracking branch is gone, plus any branch
# whose PR merged on GitHub even if the remote head wasn't auto-deleted
# (squash-merges never make the branch tip an ancestor of main, so the
# ": gone]" check alone misses those)
gbc() {
    git fetch --prune
    git branch -vv | grep ': gone]' | awk '{print $1}' | xargs -r git branch -D

    local current
    current=$(git branch --show-current)

    # fast local check: branch tip already an ancestor of main (true merge)
    git branch --merged main --format='%(refname:short)' | while read -r b; do
        [[ "$b" == "$current" || "$b" == "main" ]] && continue
        git branch -D "$b"
    done

    # slow fallback: squash-merges never land as an ancestor, so ask GitHub
    git branch --format='%(refname:short)' | while read -r b; do
        [[ "$b" == "$current" || "$b" == "main" ]] && continue
        if gh pr view "$b" --json state -q .state 2>/dev/null | grep -q MERGED; then
            git branch -D "$b"
        fi
    done
}

# delete remote (origin) branches that are merged into main/master, or stale by age (default 90d)
# defaults to dry-run; pass --delete to actually delete; pass --closed-prs to require age AND a closed/merged PR
gbdm() {
    git rev-parse --git-dir >/dev/null 2>&1 || { echo "Not a git repository" >&2; return 1; }
    local dry_run=1
    local days=90
    local closed_prs_only=0
    for arg in "$@"; do
        if [[ "$arg" == "--delete" ]]; then
            dry_run=0
        elif [[ "$arg" == "--closed-prs" ]]; then
            closed_prs_only=1
        elif [[ "$arg" == <-> ]]; then
            days="$arg"
        fi
    done
    if (( closed_prs_only )) && ! command -v gh >/dev/null 2>&1; then
        echo "--closed-prs requires the gh CLI." >&2
        return 1
    fi
    git fetch --prune origin
    local current
    current="$(git branch --show-current)"
    local base
    if git show-ref --verify --quiet refs/remotes/origin/main; then
        base="origin/main"
    elif git show-ref --verify --quiet refs/remotes/origin/master; then
        base="origin/master"
    else
        echo "No origin/main or origin/master found." >&2
        return 1
    fi
    local cutoff
    cutoff="$(date -v-"${days}"d +%s 2>/dev/null || date -d "-${days} days" +%s)"
    local -A seen
    local branches=()
    local branch
    local criteria_desc
    if (( closed_prs_only )); then
        while IFS=$'\t' read -r ref ts; do
            branch="${ref#refs/remotes/origin/}"
            [[ "$branch" == "HEAD" || "$branch" == "main" || "$branch" == "master" || "$branch" == "$current" ]] && continue
            (( ts >= cutoff )) && continue
            [[ -n "${seen[$branch]}" ]] && continue
            seen[$branch]=1
            branches+=("$branch")
        done < <(git for-each-ref --format='%(refname)%09%(committerdate:unix)' refs/remotes/origin)
        local candidates=("${branches[@]}")
        branches=()
        local states has_open has_any
        for branch in "${candidates[@]}"; do
            states="$(gh pr list --head "$branch" --state all --json state -q '.[].state' 2>/dev/null)"
            has_any=0
            has_open=0
            [[ -n "$states" ]] && has_any=1
            [[ "$states" == *OPEN* ]] && has_open=1
            (( has_any && !has_open )) && branches+=("$branch")
        done
        criteria_desc="no activity >${days}d AND has a closed/merged PR"
    else
        while IFS= read -r ref; do
            branch="${ref#origin/}"
            [[ "$branch" == "HEAD" || "$branch" == "main" || "$branch" == "master" || "$branch" == "$current" ]] && continue
            [[ -n "${seen[$branch]}" ]] && continue
            seen[$branch]=1
            branches+=("$branch")
        done < <(git branch -r --merged "$base" | sed 's/^[[:space:]]*//' | grep '^origin/' | grep -v ' -> ')
        while IFS=$'\t' read -r ref ts; do
            branch="${ref#refs/remotes/origin/}"
            [[ "$branch" == "HEAD" || "$branch" == "main" || "$branch" == "master" || "$branch" == "$current" ]] && continue
            (( ts >= cutoff )) && continue
            [[ -n "${seen[$branch]}" ]] && continue
            seen[$branch]=1
            branches+=("$branch")
        done < <(git for-each-ref --format='%(refname)%09%(committerdate:unix)' refs/remotes/origin)
        criteria_desc="merged into ${base}, or no activity >${days}d"
    fi
    if (( ${#branches[@]} == 0 )); then
        echo "No branches found matching: ${criteria_desc}."
        return 0
    fi
    if (( dry_run )); then
        echo "Would delete these ${#branches[@]} branch(es) (${criteria_desc}):"
        printf '  %s\n' "${branches[@]}"
        return 0
    fi
    echo "Deleting ${#branches[@]} branch(es) from origin (${criteria_desc}):"
    printf '  %s\n' "${branches[@]}"
    if ! command -v gh >/dev/null 2>&1; then
        echo "gh CLI not found, falling back to git push --delete" >&2
        git push origin --delete "${branches[@]}"
        return $?
    fi
    local ok=0 failed=0
    for branch in "${branches[@]}"; do
        if gh api -X DELETE "repos/{owner}/{repo}/git/refs/heads/${branch}" >/dev/null 2>&1; then
            ok=$(( ok + 1 ))
        else
            failed=$(( failed + 1 ))
            echo "  failed: ${branch}" >&2
        fi
    done
    echo "Deleted ${ok} branch(es), ${failed} failed."
}

# remove all non-main worktrees and prune stale entries
gwc() {
    git rev-parse --git-dir >/dev/null 2>&1 || { echo "Not a git repository" >&2; return 1; }
    local main_wt
    main_wt="$(git rev-parse --show-toplevel)"
    local wts=()
    while IFS= read -r line; do
        [[ "$line" == worktree\ * ]] || continue
        local wt="${line#worktree }"
        [[ "$wt" == "$main_wt" ]] && continue
        wts+=("$wt")
    done < <(git worktree list --porcelain)
    if (( ${#wts[@]} == 0 )); then
        git worktree prune
        echo "No extra worktrees found. Pruned stale entries."
        return 0
    fi
    for wt in "${wts[@]}"; do
        echo "Removing worktree: $wt"
        git worktree remove "$wt" --force
    done
    git worktree prune
    echo "Removed ${#wts[@]} worktree(s)."
}

# delete untracked files/dirs (git clean -fd); defaults to dry-run, pass --force to actually delete
# pass -e/--exclude <pathspec> (repeatable) to keep specific untracked paths
guc() {
    git rev-parse --git-dir >/dev/null 2>&1 || { echo "Not a git repository" >&2; return 1; }
    local force=0
    local excludes=()
    while (( $# )); do
        case "$1" in
            --force) force=1; shift ;;
            -e|--exclude) excludes+=("$2"); shift 2 ;;
            *) echo "Usage: guc [--force] [-e <pathspec>]..." >&2; return 1 ;;
        esac
    done
    local -a exclude_args=()
    for ex in "${excludes[@]}"; do
        exclude_args+=(-e "$ex")
    done
    if (( force )); then
        git clean -fd "${exclude_args[@]}"
    else
        echo "Dry run (pass --force to delete):"
        git clean -nd "${exclude_args[@]}"
    fi
}

# squash all commits on current branch into one
gfs() {
    local msg="${1:?Usage: gfs \"commit message\"}"
    local base
    if git show-ref --verify --quiet refs/heads/main; then
        base="main"
    elif git show-ref --verify --quiet refs/heads/master; then
        base="master"
    else
        echo "Error: neither 'main' nor 'master' branch found" >&2
        return 1
    fi
    local current
    current="$(git branch --show-current)"
    if [[ "$current" == "$base" ]]; then
        echo "Error: refusing to squash on '$base'" >&2
        return 1
    fi
    git reset --soft "$(git merge-base "$base" HEAD)" && git commit -m "$msg"
}

# alias list-ports="lsof -i -P -n | grep LISTEN"

export PATH="$HOME/.local/bin:$PATH"
export ASDF_HASHICORP_OVERWRITE_ARCH=amd64
[[ ! -d "${ASDF_DATA_DIR:-$HOME/.asdf}/shims" ]] || path=("${ASDF_DATA_DIR:-$HOME/.asdf}/shims" "${path[@]}")
#export CLAUDE_CODE_DISABLE_1M_CONTEXT=1
export ENABLE_TOOL_SEARCH=true

# GPG signing support (disabled — no secret key present; git signing off too)
# export GPG_TTY=$(tty)

# The next line updates PATH for the Google Cloud SDK.
if [ -f "$HOME/Downloads/google-cloud-sdk/path.zsh.inc" ]; then . "$HOME/Downloads/google-cloud-sdk/path.zsh.inc"; fi

# The next line enables shell command completion for gcloud.
if [ -f "$HOME/Downloads/google-cloud-sdk/completion.zsh.inc" ]; then . "$HOME/Downloads/google-cloud-sdk/completion.zsh.inc"; fi

# pnpm
export PNPM_HOME="$HOME/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end

if [[ "$(uname)" == "Darwin" ]]; then
  export PATH="$PATH:$HOME/Library/Python/3.10/bin"
fi

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
[ -s "$BUN_INSTALL/_bun" ] && source "$BUN_INSTALL/_bun"

# mise
if (( $+commands[mise] )); then eval "$(mise activate zsh)"; fi
