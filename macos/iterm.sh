#!/bin/sh
# iTerm2 stores padding globally rather than in the dynamic profile.
set -eu
defaults write com.googlecode.iterm2 TerminalMargin -int 16
defaults write com.googlecode.iterm2 TerminalVMargin -int 12
