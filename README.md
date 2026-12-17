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
