#!/bin/bash
set -e

DOTFILES="$(cd "$(dirname "$0")" && pwd)"

OS="$(uname -s)"
case "$OS" in
  Darwin) IS_MACOS=1 ;;
  Linux)  IS_MACOS=0 ;;
  *) echo "Unsupported OS: $OS" >&2; exit 1 ;;
esac

# --- Helpers ---

log() {
  printf '\033[1;34m%s\033[0m\n' "$*"
}

symlink() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    log "already linked: $dst"
    return
  fi
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    log "backing up: $dst -> $dst.backup"
    mv "$dst" "$dst.backup"
  fi
  ln -sfn "$src" "$dst"
  log "linked: $dst -> $src"
}

merge_json() {
  local src="$1" dst="$2"
  if ! command -v jq &>/dev/null; then
    log "warning: jq not found, skipping merge for $dst"
    return 1
  fi
  if ! jq empty "$dst" 2>/dev/null; then
    log "warning: invalid JSON in $dst, skipping merge"
    return 1
  fi
  if ! jq empty "$src" 2>/dev/null; then
    log "warning: invalid JSON in $src, skipping merge"
    return 1
  fi
  local merged
  merged=$(jq -s '.[1] * .[0]' "$src" "$dst") || return 1
  printf '%s\n' "$merged" > "$src"
  log "merged JSON: $dst -> $src"
}

merge_gitconfig() {
  local src="$1" dst="$2"
  if ! command -v git &>/dev/null; then
    log "warning: git not found, skipping merge for $dst"
    return 1
  fi
  local key value
  while IFS='=' read -r key value; do
    [ -z "$key" ] && continue
    if ! git config --file "$src" --get "$key" &>/dev/null; then
      git config --file "$src" "$key" "$value"
      log "merged gitconfig key: $key"
    fi
  done < <(git config --file "$dst" --list 2>/dev/null)
}

merge_keyvalue() {
  local src="$1" dst="$2"
  local key line
  while IFS= read -r line; do
    [[ "$line" =~ ^[[:space:]]*$ || "$line" =~ ^[[:space:]]*# ]] && continue
    key="${line%%=*}"
    key="${key%%[[:space:]]*}"
    if ! grep -q "^${key}[[:space:]]*=" "$src" 2>/dev/null; then
      printf '%s\n' "$line" >> "$src"
      log "merged key-value: $key"
    fi
  done < "$dst"
}

merge_and_symlink() {
  local src="$1" dst="$2" format="$3"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    log "already linked: $dst"
    return
  fi
  if [ -e "$dst" ] && [ ! -L "$dst" ] && [ "$format" != "none" ]; then
    case "$format" in
      json)      merge_json "$src" "$dst" || log "warning: merge failed for $dst, falling back to backup" ;;
      gitconfig) merge_gitconfig "$src" "$dst" || log "warning: merge failed for $dst, falling back to backup" ;;
      keyvalue)  merge_keyvalue "$src" "$dst" || log "warning: merge failed for $dst, falling back to backup" ;;
    esac
  fi
  symlink "$src" "$dst"
}

brew_install() {
  if brew list --formula "$1" &>/dev/null; then
    log "already installed: $1"
  else
    log "installing: $1"
    brew install "$1"
  fi
}

cask_install() {
  if brew list --cask "$1" &>/dev/null; then
    log "already installed (cask): $1"
  else
    log "installing (cask): $1"
    brew install --cask "$1" || log "warning: failed to install $1 (may already exist outside Homebrew)"
  fi
}

apt_install() {
  if dpkg -s "$1" &>/dev/null; then
    log "already installed: $1"
  else
    log "installing: $1"
    sudo apt-get install -y "$1" || log "warning: failed to install $1"
  fi
}

npm_install_global() {
  if npm ls -g --depth=0 "$1" &>/dev/null; then
    log "already installed (npm): $1"
  else
    log "installing (npm): $1"
    npm install -g "$1"
  fi
}

curl_install() {
  local cmd="$1" url="$2"
  if command -v "$cmd" &>/dev/null; then
    log "already installed: $cmd"
  else
    log "installing: $cmd"
    curl -fsSL "$url" | sh
  fi
}

prompt_install() {
  local name="$1" desc="$2" type="${3:-formula}"
  printf '\033[1;33m  install %s (%s)? [y/N] \033[0m' "$name" "$desc"
  read -r choice
  if [[ "$choice" =~ ^[Yy]$ ]]; then
    if [ "$type" = "cask" ]; then
      cask_install "$name"
    else
      brew_install "$name"
    fi
  fi
}

prompt_run() {
  local name="$1" desc="$2" fn="$3"
  printf '\033[1;33m  install %s (%s)? [y/N] \033[0m' "$name" "$desc"
  read -r choice
  if [[ "$choice" =~ ^[Yy]$ ]]; then
    "$fn"
  fi
}

# --- Optional tool installers (Linux) ---

install_dbt_linux() {
  command -v dbt &>/dev/null && { log "already installed: dbt"; return; }
  if command -v pipx &>/dev/null; then
    pipx install dbt-core
  else
    python3 -m pip install --user dbt-core
  fi
}

install_helm_linux() {
  command -v helm &>/dev/null && { log "already installed: helm"; return; }
  curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
}

install_sqlc_linux() {
  command -v sqlc &>/dev/null && { log "already installed: sqlc"; return; }
  go install github.com/sqlc-dev/sqlc/cmd/sqlc@latest
}

install_flyctl_linux() {
  command -v flyctl &>/dev/null && { log "already installed: flyctl"; return; }
  curl -L https://fly.io/install.sh | sh
}

install_goreleaser_linux() {
  command -v goreleaser &>/dev/null && { log "already installed: goreleaser"; return; }
  go install github.com/goreleaser/goreleaser/v2@latest
}

install_golangci_lint_linux() {
  command -v golangci-lint &>/dev/null && { log "already installed: golangci-lint"; return; }
  curl -sSfL https://raw.githubusercontent.com/golangci/golangci-lint/master/install.sh | sh -s -- -b "$(go env GOPATH)/bin"
}

install_golang_migrate_linux() {
  command -v migrate &>/dev/null && { log "already installed: golang-migrate"; return; }
  go install -tags 'postgres' github.com/golang-migrate/migrate/v4/cmd/migrate@latest
}

install_buf_linux() {
  command -v buf &>/dev/null && { log "already installed: buf"; return; }
  go install github.com/bufbuild/buf/cmd/buf@latest
}

install_pnpm_linux() {
  command -v pnpm &>/dev/null && { log "already installed: pnpm"; return; }
  npm install -g pnpm
}

# --- Prerequisites ---

if [ "$IS_MACOS" = 1 ]; then
  if ! xcode-select -p &>/dev/null; then
    log "installing Xcode Command Line Tools..."
    xcode-select --install
    echo "Press enter after Xcode CLT installation completes."
    read -r
  fi

  if ! command -v brew &>/dev/null; then
    log "installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv)"
  fi
else
  log "updating apt package index..."
  sudo apt-get update -y
  for p in curl git zsh build-essential ca-certificates gnupg; do
    apt_install "$p"
  done
fi

# --- Core packages ---

if [ "$IS_MACOS" = 1 ]; then
  formulae=(bat eza fzf gh go hunk jq mkcert neovim node the_silver_searcher zoxide starship direnv nvm borders)
  for f in "${formulae[@]}"; do
    brew_install "$f"
  done

  casks=(nikitabobko/tap/aerospace arc visual-studio-code ghostty font-hack-nerd-font k9s jesseduffield/lazydocker/lazydocker claude-code)
  for c in "${casks[@]}"; do
    cask_install "$c"
  done
else
  linux_pkgs=(bat fzf jq mkcert neovim silversearcher-ag zoxide direnv golang-go)
  for p in "${linux_pkgs[@]}"; do
    apt_install "$p"
  done
  apt_install eza

  if command -v gh &>/dev/null; then
    log "already installed: gh"
  else
    log "installing: gh"
    curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
    sudo chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
    sudo apt-get update -y
    apt_install gh
  fi

  if command -v starship &>/dev/null; then
    log "already installed: starship"
  else
    log "installing: starship"
    curl -sS https://starship.rs/install.sh | sh -s -- -y
  fi

  log "skipping node (already provisioned on this devbox), hunk/nvm/borders (macOS-only or no linux equivalent)"

  # --- GUI apps skipped on headless devbox ---
  log "skipping aerospace, arc, visual-studio-code, ghostty, font-hack-nerd-font (GUI apps, no display on this devbox)"

  if command -v claude &>/dev/null; then
    log "already installed: claude-code"
  else
    npm_install_global @anthropic-ai/claude-code
  fi

  if command -v k9s &>/dev/null; then
    log "already installed: k9s"
  elif command -v snap &>/dev/null; then
    log "installing: k9s (snap)"
    sudo snap install k9s --devmode || log "warning: failed to install k9s"
  else
    log "warning: snap not available, skipping k9s (install manually)"
  fi

  if command -v lazydocker &>/dev/null; then
    log "already installed: lazydocker"
  else
    log "installing: lazydocker"
    curl -fsSL https://raw.githubusercontent.com/jesseduffield/lazydocker/master/scripts/install_update_linux.sh | bash || log "warning: failed to install lazydocker"
  fi
fi

# --- Optional tools ---

printf '\033[1;33minstall optional tools? [y/N] \033[0m'
read -r install_optional
if [[ "$install_optional" =~ ^[Yy]$ ]]; then
  if [ "$IS_MACOS" = 1 ]; then
    prompt_install dbt            "data build tool"
    prompt_install helm           "kubernetes package manager"
    prompt_install kubeseal       "sealed secrets for k8s"
    prompt_install nmap           "network scanner"
    prompt_install postgresql@14  "postgres database"
    prompt_install sqlc           "generate Go from SQL"
    prompt_install flyctl         "fly.io CLI"
    prompt_install goreleaser     "release automation for Go"
    prompt_install golangci-lint  "Go linter"
    prompt_install golang-migrate "database migrations"
    prompt_install elixir         "elixir language"
    prompt_install buf            "protobuf tooling"
    prompt_install pnpm           "fast, disk-efficient package manager"
  else
    prompt_run dbt            "data build tool"                     install_dbt_linux
    prompt_run helm           "kubernetes package manager"          install_helm_linux
    prompt_run nmap           "network scanner"                     "apt_install nmap"
    prompt_run sqlc           "generate Go from SQL"                install_sqlc_linux
    prompt_run flyctl         "fly.io CLI"                           install_flyctl_linux
    prompt_run goreleaser     "release automation for Go"            install_goreleaser_linux
    prompt_run golangci-lint  "Go linter"                            install_golangci_lint_linux
    prompt_run golang-migrate "database migrations"                 install_golang_migrate_linux
    prompt_run elixir         "elixir language"                     "apt_install elixir"
    prompt_run buf            "protobuf tooling"                    install_buf_linux
    prompt_run pnpm           "fast, disk-efficient package manager" install_pnpm_linux
    log "skipping kubeseal (no reliable non-interactive installer; see github.com/bitnami-labs/sealed-secrets/releases)"
    log "skipping postgresql@14 (psql client already provisioned on this devbox)"
  fi
else
  log "skipping optional tools"
fi

# --- Agent tooling (axi + kunchenguid) ---

# npm-distributed CLIs
npm_globals=(gh-axi gnhf lavish-axi)
for p in "${npm_globals[@]}"; do
  npm_install_global "$p"
done

# lavish-axi session hooks (writes to ~/.claude/settings.json — idempotent)
if command -v lavish-axi &>/dev/null; then
  log "configuring lavish-axi hooks..."
  lavish-axi setup hooks || log "warning: lavish-axi setup hooks failed"
fi

# curl-installed binaries
curl_install no-mistakes "https://raw.githubusercontent.com/kunchenguid/no-mistakes/main/docs/install.sh"
curl_install treehouse  "https://kunchenguid.github.io/treehouse/install.sh"

# firstmate: no binary to install — clone and launch with your agent harness
FIRSTMATE_DIR="$HOME/Developer/firstmate"
if [ ! -d "$FIRSTMATE_DIR" ]; then
  printf '\033[1;33mclone firstmate to %s? [y/N] \033[0m' "$FIRSTMATE_DIR"
  read -r clone_fm
  if [[ "$clone_fm" =~ ^[Yy]$ ]]; then
    git clone https://github.com/kunchenguid/firstmate "$FIRSTMATE_DIR"
    log "cloned firstmate -> $FIRSTMATE_DIR (run 'cd $FIRSTMATE_DIR && claude')"
  fi
else
  log "already cloned: firstmate"
fi

# --- Bun + ccusage ---

if ! command -v bun &>/dev/null && [ ! -x "$HOME/.bun/bin/bun" ]; then
  log "installing bun..."
  curl -fsSL https://bun.sh/install | bash
else
  log "already installed: bun"
fi

if [ ! -x "$HOME/.bun/bin/ccusage" ]; then
  log "installing ccusage globally..."
  "$HOME/.bun/bin/bun" install -g ccusage
else
  log "already installed: ccusage"
fi

# --- Oh My Zsh ---

if [ ! -d "$HOME/.oh-my-zsh" ]; then
  log "installing Oh My Zsh..."
  RUNZSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
else
  log "already installed: oh-my-zsh"
fi

# --- NVM directory ---

if [ ! -d "$HOME/.nvm" ]; then
  mkdir -p "$HOME/.nvm"
  log "created ~/.nvm directory"
fi

# --- Symlinks ---

if [ "$IS_MACOS" = 1 ]; then
  merge_and_symlink "$DOTFILES/.aerospace.toml"              "$HOME/.aerospace.toml"                                      none
  merge_and_symlink "$DOTFILES/vscode/settings.json"         "$HOME/Library/Application Support/Code/User/settings.json"   json
  merge_and_symlink "$DOTFILES/vscode/mac-keybindings.json"  "$HOME/Library/Application Support/Code/User/keybindings.json" json
else
  log "skipping .aerospace.toml, vscode settings/keybindings (no GUI apps on this devbox)"
fi
merge_and_symlink "$DOTFILES/.gitconfig"                   "$HOME/.gitconfig"                                            gitconfig
merge_and_symlink "$DOTFILES/.zshrc"                       "$HOME/.zshrc"                                                none
merge_and_symlink "$DOTFILES/ghostty_config"               "$HOME/.config/ghostty/config"                                keyvalue
merge_and_symlink "$DOTFILES/nvim"                         "$HOME/.config/nvim"                                          none
symlink "$DOTFILES/.claude/statusline-command.sh"          "$HOME/.claude/statusline-command.sh"
symlink "$DOTFILES/.codex/rules/default.rules"             "$HOME/.codex/rules/default.rules"

# --- Agent skills and global instructions ---

DOTFILES="$DOTFILES" bash "$DOTFILES/scripts/agent-setup.sh"

# --- Starship preset ---

if [ ! -f "$HOME/.config/starship.toml" ]; then
  log "applying starship gruvbox-rainbow preset..."
  mkdir -p "$HOME/.config"
  starship preset gruvbox-rainbow -o "$HOME/.config/starship.toml"
else
  log "already exists: ~/.config/starship.toml"
fi

log "setup complete!"
