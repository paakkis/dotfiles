# Dotfiles

One checkout per machine. GNU Stow links each package into `$HOME`, so editing
`~/.zshrc`, `~/.tmux.conf` or `~/.config/nvim/init.lua` edits this repository.
Neovim lives here, including its plugin lockfile. No submodules.

## Install

Use Homebrew on macOS, or Ubuntu/Debian inside WSL. Clone into the Linux home
directory, not `/mnt/c`. Start with Git installed.

```sh
git clone https://github.com/paakkis/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

The script installs core tools, links configs, and fetches Oh My Zsh and tmux
plugins if missing. It uses `/bin/zsh` for tmux. On WSL, run `chsh -s /bin/zsh`
and reopen the distro to make Zsh the login shell too. Start `nvim` to let
lazy.nvim install plugins. Install language runtimes such as Node as needed.

| Platform | Packages |
| --- | --- |
| Both | `zsh`, `tmux`, `nvim`, `git`, `opencode` |
| macOS | `iterm2`, `ghostty`, `sketchybar`, `skhd`, `yabai`, `borders` |

`bash` is optional. Leave the distro's `.bashrc` alone unless you want it.
OpenCode and the Mac desktop apps are configured here, installed separately.

### Existing machine

With Stow installed, preview the links with `./install.sh --dry-run`. Stow
reports conflicting files rather than overwriting them. Back up those paths,
including old symlinks, then rerun the installer. For example:

```sh
backup=$(mktemp -d "$HOME/dotfiles-backup.XXXXXX")
mv ~/.zshrc "$backup/"         # only if it conflicts
mv ~/.config/nvim "$backup/"   # keep the old checkout and its .git together
./install.sh --config-only
```

Keep secrets, private aliases and per-machine paths in `~/.zshrc.local`
(`chmod 600 ~/.zshrc.local`), and Git identity and credentials in `~/.gitconfig`.
Keep login settings in `~/.zprofile`. `examples/` has just the portable parts
of the jist and tiket configs; merge those into the local TOML files.

## Everyday use

```sh
cd ~/dotfiles
git status
git add packages/nvim packages/tmux
git commit -m 'Update editor and tmux'
git push

# Other machine
cd ~/dotfiles
git pull --ff-only
./install.sh --config-only
```

Existing links pick up edits immediately. Reopen the app or reload its config
as needed. Run the config-only command after adding new files or packages.

Each package mirrors the home directory. For example, put a new app's config
in `packages/foo/.config/foo/`, then add `foo` to the appropriate list in
`install.sh`. To link or unlink just one package from the repository root:

```sh
stow -d packages -t "$HOME" nvim
stow -D -d packages -t "$HOME" nvim
```

Unlinking leaves the source files in Git. Move any previous backup back into
place after unlinking.

## macOS

- **iTerm2**: the Ember dynamic profile inherits from `zsh`. Name the base
  profile `zsh`, select Ember as default, then open a new window. Run
  `sh macos/iterm.sh` for 16 × 12 padding and restart iTerm2.
- **Desktop**: install [yabai](https://github.com/asmvik/yabai),
  [skhd](https://github.com/asmvik/skhd), [JankyBorders](https://github.com/FelixKratz/JankyBorders)
  and [SketchyBar](https://github.com/FelixKratz/SketchyBar) as desired.
  SketchyBar needs [SbarLua](https://github.com/FelixKratz/SbarLua) in
  `~/.local/share/sketchybar_lua` and Xcode command line tools. It builds its
  helpers on startup. Desktop permissions, services and the optional yabai
  scripting addition are per-machine setup.

## Windows desktop

[GlazeWM](https://github.com/glzr-io/glazewm) handles tiling and global
shortcuts. [Zebar](https://github.com/glzr-io/zebar) runs the Ember bar on
each monitor. Install **Fantasque Sans Mono Nerd Font** (Mono variant)
for text and **JetBrains Mono Nerd Font** for icons. Click a workspace
to switch, click the speaker to mute, or scroll over it to adjust volume.
The arrows show upload and download rates.
Tested with GlazeWM 3.10.1 and Zebar 3.3.1. The bar loads the
Zebar client from esm.sh, so it needs internet access on first launch.

Run `bash windows/install-desktop.sh` from the repo in WSL. This copies
the configs into `%USERPROFILE%\.glzr` and prints a dated backup path.
Rerun after edits. Start GlazeWM or press **Alt+Shift+R** to reload it.
If Zebar is already running, exit it from its tray menu and run `zebar.exe`
to reload its startup settings. To undo, copy the backup's `glazewm` and
`zebar` folders back into `.glzr`, then reload both apps.

### Windows sign-in

On this PC, `shell:startup` contains a shortcut to
`C:\Program Files\glzr.io\GlazeWM\glazewm.exe`. On another PC, enable
**Run on system startup** in the GlazeWM tray menu once. Use only one
startup method. Remove the shortcut to disable automatic startup here.

Each time GlazeWM starts, `windows/glazewm/startup.ps1` opens missing
apps and restores minimized windows. The rules in `config.yaml` also
apply to newly opened windows and when you reload the config.

| Workspace | Monitor | Apps |
| --- | --- | --- |
| 1 | Left | Zen |
| 2 | Left | Windows Terminal (launches Ubuntu via WSL) |
| 3 | Left | Discord and TeamSpeak 3 |
| 4 | Right | Steam and Spotify |

All Windows Terminal profiles share the workspace 2 rule. Set
`"launchMode": "focus"` in Terminal's global settings to hide the tab
and title bars while tiled. Add
`{ "id": "Terminal.ToggleFocusMode", "keys": "ctrl+shift+f11" }` to
`keybindings` to toggle them. Startup uses
a non-elevated profile with `wsl.exe -d Ubuntu --cd ~` so it can start
without an administrator prompt. If a Terminal window is already managed,
the script reuses it without checking which shell is running. The launch
commands assume the standard install paths and Microsoft Store Spotify.

### Windows shortcuts

**Win** below means **left Win** (Mac Cmd). These are global shortcuts;
**Alt+Shift+P** pauses/resumes GlazeWM when an app needs the same keys
(e.g. browser history on Alt+Left or Save As on Ctrl+Shift+S).

| Shortcut | Action |
| --- | --- |
| Win+Enter / Alt+Enter / Alt+Shift+Enter | Windows Terminal / Brave / Zen |
| Alt+arrows | Focus in direction |
| Alt+Shift+arrows or Win+Shift+arrows | Move in direction |
| Win+Alt+1…9, 0 or Win+AltGr+1…9, 0 | Focus workspace 1…10 |
| Win+Shift+1…9, 0 | Move window there and follow |
| Win+Alt+Z / X / C | Previous / recent / next workspace |
| Win+Shift+Z / X / C | Move and follow to previous / recent / next |
| Win+Alt+N / Win+Shift+N | First unused workspace / take window along |
| Ctrl+Win+Z / C or Ctrl+Win+1…3 | Send to previous / next or numbered monitor and follow |
| Alt+Shift+WASD / Ctrl+Alt+Shift+WASD | Grow / shrink 20 px (A/D width, W/S height); Win+Shift+S stays available for screenshots |
| Ctrl+Shift+WASD | Nudge floating window 20 px |
| Alt+E / Ctrl+Alt+A,D / Ctrl+Alt+W,S | Toggle split / horizontal / vertical |
| Alt+F | Toggle fullscreen |
| Alt+T / Alt+Shift+T | Toggle centered float at 90% / 50% |
| Alt+P | Float top-right at 20%, always on top |
| Ctrl+Alt+Z / X | Tile / float the focused window |
| Ctrl+W | Close the focused window (overrides browser close-tab and terminal delete-word) |
| Alt+Space | Cycle focus between tiled, floating and fullscreen windows |
| Alt+Shift+R / Alt+Shift+E | Reload / exit GlazeWM |

Workspaces 1–4 stay active once opened. Empty workspaces 5–10 disappear
when you leave them. GlazeWM combines swap and
warp into directional move, resizes by axis, and sets split orientation
without choosing the insertion side. The macOS tree transforms, balance,
sticky windows, parent zoom, space-wide floating layout and border/gap
toggles aren't mapped. Windows 11 controls border thickness. For Firefox,
change `brave.exe` to `firefox.exe` in `windows/glazewm/config.yaml`.

## Windows Terminal + WSL

Install **Fantasque Sans Mono Nerd Font** on Windows. Add the object in
`windows/Ember.json` to the `schemes` array in Windows Terminal's settings JSON.
Merge these fields into your WSL profile, keeping its existing GUID and command:

```json
{
  "colorScheme": "Ember",
  "font": { "face": "FantasqueSansM Nerd Font Mono", "size": 12 },
  "padding": "16, 12"
}
```

tmux uses `Ctrl-a` as prefix. In copy mode, `y` uses `clip.exe` on WSL
and `pbcopy` on macOS.
