# Shared by macOS and WSL. Keep machine-specific exports in ~/.zshrc.local.
typeset -U path PATH
for brew_bin in /opt/homebrew/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
  if [[ -x $brew_bin ]] && ! (( $+commands[brew] )); then
    eval "$("$brew_bin" shellenv)"
  fi
done
unset brew_bin

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"
plugins=(git)
if [[ -r $ZSH/oh-my-zsh.sh ]]; then
  source "$ZSH/oh-my-zsh.sh"
fi

export NVM_DIR="$HOME/.nvm"
[[ -s $NVM_DIR/nvm.sh ]] && source "$NVM_DIR/nvm.sh"
[[ -s $NVM_DIR/bash_completion ]] && source "$NVM_DIR/bash_completion"
[[ -r ~/.cargo/env ]] && source ~/.cargo/env

if [[ $OSTYPE == darwin* ]]; then
  [[ -d ~/.spicetify ]] && path+=("$HOME/.spicetify")
  if java17=$(/usr/libexec/java_home -F -v 17 2>/dev/null); then
    export JAVA_HOME="$java17"
    path=("$JAVA_HOME/bin" $path)
  fi
  unset java17
elif [[ -d /usr/local/go ]]; then
  path+=(/usr/local/go/bin "${GOPATH:-$HOME/go}/bin")
fi
path=("$HOME/.local/bin" $path)

alias hgrep='history | grep --color=auto '
alias tf='terraform'
alias dbtf="$HOME/.local/bin/dbt"

countlines() {
  if [[ -z $1 ]]; then
    echo "Usage: countlines <extension>"
    return 1
  fi
  git ls-files -z -- "*.$1" | xargs -0 wc -l | awk '$NF != "total" {total += $1} END {print total + 0}'
}

if [[ -r ~/.zshrc.local ]]; then
  source ~/.zshrc.local
fi
