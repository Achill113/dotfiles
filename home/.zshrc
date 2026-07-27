# oh-my-zsh
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="gnzh"
plugins=(history history-substring-search)
source $ZSH/oh-my-zsh.sh

# Omarchy environment
export OMARCHY_PATH=$HOME/.local/share/omarchy
export PATH=$OMARCHY_PATH/bin:$PATH:$HOME/.local/bin
export SUDO_EDITOR="$EDITOR"
export BAT_THEME=ansi
export MANROFFOPT="-c"
export MANPAGER="sh -c 'col -bx | bat -l man -p'"

# env (uv, mise, etc.)
. "$HOME/.local/bin/env"

# Homebrew
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv zsh)"

# Omarchy aliases and functions
source ~/.local/share/omarchy/default/bash/aliases
for f in $OMARCHY_PATH/default/bash/fns/*; do source "$f"; done

# History
setopt APPEND_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE SHARE_HISTORY
HISTSIZE=32768
SAVEHIST=32768

# Tool integrations
if command -v mise &> /dev/null; then
  eval "$(mise activate zsh)"
fi

if command -v zoxide &> /dev/null; then
  eval "$(zoxide init zsh)"
fi

if command -v fzf &> /dev/null; then
  source /home/linuxbrew/.linuxbrew/opt/fzf/shell/completion.zsh 2>/dev/null
  source /home/linuxbrew/.linuxbrew/opt/fzf/shell/key-bindings.zsh 2>/dev/null
fi

# Sessionizer: C-f outside tmux
if [[ -z "$TMUX" ]]; then
  tmux-sessionizer-widget() {
    BUFFER="tmux-sessionizer"
    zle accept-line
  }
  zle -N tmux-sessionizer-widget
  bindkey '^f' tmux-sessionizer-widget
fi

# Autosuggestions + syntax highlighting (syntax highlighting must be sourced last)
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
