# REMINDER
#
# `.zshrc' is sourced in interactive shells. It should contain commands to set
# up aliases, functions, options, key bindings, etc.

# Disabling global RC files for ZSH on MacOS
# I found that the /etc/zprofile file is running MacOS specific path_helper
# which is adding paths but also reorder the paths that already exist.
# But I still want to run /etc/zshrc
if [[ $(uname) == "Darwin" ]]; then
    source /etc/zshrc
fi

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

setopt HIST_VERIFY # print history command before executing it (eg. !! or !:3)
setopt INC_APPEND_HISTORY # add to history as commands execute
setopt EXTENDED_HISTORY # include start and execution time in history
setopt HIST_IGNORE_DUPS # do not capture repeated adjacent commands
setopt HIST_EXPIRE_DUPS_FIRST # remove duplicate commands first when history is full
setopt HIST_FIND_NO_DUPS # do not include any dups (event non-adjacent) in find results (up arrow or search)
setopt HIST_IGNORE_SPACE # commands run with a leading space will not be stored in history
setopt HIST_NO_STORE # do not store history or fc commands in the history (inspecting history will not contribute to history)
setopt HIST_NO_FUNCTIONS # do not store function definitions in the history

# Make sure Zinit is installed
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"
[ ! -d $ZINIT_HOME ] && mkdir -p "$(dirname $ZINIT_HOME)"
[ ! -d $ZINIT_HOME/.git ] && git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
source "${ZINIT_HOME}/zinit.zsh"

# Zinit packages - load powerlevel right away, then everything else
zinit ice depth=1
zinit light romkatv/powerlevel10k
zinit wait'0' lucid light-mode for \
    zsh-users/zsh-syntax-highlighting \
    zsh-users/zsh-completions \
    zsh-users/zsh-autosuggestions \
    Aloxaf/fzf-tab \
    # zinit light jeffreytse/zsh-vi-mode

# Load completions
autoload -U compinit && compinit
setopt complete_aliases

zinit cdreplay -q # replay cache completion

zstyle ':completion:*' matcher-list 'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' ''
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'

# Initialize zoxide - a better cd command
eval "$(zoxide init --cmd zd zsh)"

# Run RVM so that we can automatically switch Ruby versions
if [[ -f ~/.rvm/scripts/rvm ]]; then
    source ~/.rvm/scripts/rvm
fi

# load other files (including machine specific ones)
if [[ -d ~/.zshrc.d ]]; then
    for file in ~/.zshrc.d/*; do
        source "$file"
    done
fi

# Make sure tmux plugin manager is installed
if [[ ! -d $XDG_CONFIG_HOME/tmux/plugins/tpm ]]; then
    git clone https://github.com/tmux-plugins/tpm $XDG_CONFIG_HOME/tmux/plugins/tpm
fi

