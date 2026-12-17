#!/usr/bin/env bash
# Copy to the clipboard a command that appends useful .zshrc content on a devspace.
# Usage: dspzsh.sh

set -euo pipefail

dspzsh() {
    cat <<'OUTER' | wl-copy
cat >> ~/.zshrc <<'EOF'


# --------------------START--------------------

## Generic

alias zshrc='source ~/.zshrc'
alias mw='mwinit -o -s'
export EDITOR=nano
export VISUAL=nano

## Navigation

alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'

## Brazil

alias bvs='brazil vs'

## Software

alias code='code --reuse-window'

## Kiro

alias kiro='kiro --reuse-window'
alias kcli='kiro-cli'

## Setup

setup() {
  echo -e "Starting setup \n" \
  && mw \
  && echo -e "One-time Kiro CLI fix \n" \
  && toolbox uninstall kiro-cli \
  ; toolbox install kiro-cli --force \
  && echo -e "Kiro login \n" \
  && echo -e "Start url: https://amzn.awsapps.com/start \n" \
  && echo -e "Region: us-east-1 \n" \
  && kiro-cli login --use-device-flow \
  && echo -e "Mise setup \n" \
  && curl https://mise.run | sh \
  && mise --version \
  && mise use python@latest \
  && echo -e "Trash CLI installation \n" \
  && eval "$(mise activate bash)" \
  && hash -r \
  && python -m pip install --user trash-cli \
  && echo -e "Installing NeoFetch" \
  && sudo curl -fsSL -o /usr/local/bin/neofetch https://raw.githubusercontent.com/dylanaraps/neofetch/master/neofetch \
  && sudo chmod +x /usr/local/bin/neofetch \
  && echo "Successful setup"
}

## Bindings

bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
EOF
source ~/.zshrc
OUTER
}

dspzsh
