# dotfiles

A repository to keep track of my developer setup configuration, for portability.

things i use + their keybinds:

## [arc](https://arc.net/)

Keybindings:

- Open
- Add Split View: CMD + Shift + T
- Developer Tools: CMD + Shift + F
- Duplicate: CMD + D
- Copy Current URL: Shift + CMD + C
- Force Refresh: Shift + CMD + R
- Previous tab: option + command + up
- Next tab: option + command + down
- Switch to previous split view: Shift + CMD + left
- Switch to next split view: Shift + CMD + right
- Zoom In: CMD + +
- Zoom Out: CMD + -

## zen

Keybindings:

- Toggle Split View Grid: Shift + Ctrl + T
- Open Location: Ctrl + T
- Go Back: Ctrl + \[
- Go Forward: Ctrl + \]

Universal Settings:

- Close Tab: Ctrl + W
- Go Back: Ctrl + [
- Go Forward: Ctrl + ]
- Reload Page: Ctrl + R
- Reload Page (Skip Cache): Shift + Ctrl + R
- Go to history: Ctrl + H
- Private Browsing: Shift + Ctrl + P
- Find on Page: Ctrl + F

### extensions

- Angular DevTools
- React DevTools
- Redux DevTools
- Testing Playground
- uBlock Origin

## [raycast](https://www.raycast.com/)

- Applications:
  - Raycast: CMD + 1
  - Arc: CMD + 2
  - VSCode: CMD + 3
  - Discord: CMD + 4
  - Ghostty: CMD + 5
- Window Management:
  - Left Half: hyper + left
  - Maximize: hyper + up
  - Reasonable Size: hyper + down
  - Right Half: hyper + right
- Advanced Settings:
  - Replace occurrences of CAPS LOCK with hyper
Extensions:
- Git Repos

## [k9s](https://k9scli.io/topics/install/)

## [ghostty](https://ghostty.org/download)

## [lazydocker](https://github.com/jesseduffield/lazydocker)

## [vscode](https://code.visualstudio.com/)

## [zoxide](https://github.com/ajeetdsouza/zoxide)

## starship

starship preset gruvbox-rainbow -o ~/.config/starship.toml

## agentic workflows

Tooling for [Claude Code](https://www.anthropic.com/claude-code) and other agent harnesses. Installed by `setup.sh`.

- [gnhf](https://github.com/kunchenguid/gnhf) — "good night, have fun": orchestrator that runs autonomous agents overnight toward coding goals. `npm i -g gnhf`
- [no-mistakes](https://github.com/kunchenguid/no-mistakes) — `curl -fsSL https://raw.githubusercontent.com/kunchenguid/no-mistakes/main/docs/install.sh | sh`
- [treehouse](https://github.com/kunchenguid/treehouse) — `curl -fsSL https://kunchenguid.github.io/treehouse/install.sh | sh`
- [firstmate](https://github.com/kunchenguid/firstmate) — no install; `git clone` then launch with your agent harness (`cd firstmate && claude`)

## other

export $(grep -v '^#' .env | xargs)

## zoom

- Mute/Unmute: CMD + Space (Enable globally)
- Turn on/off video: CMD + . (Enable globally)
