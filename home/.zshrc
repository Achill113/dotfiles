# oh-my-zsh
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="gnzh"
plugins=(history history-substring-search)
source $ZSH/oh-my-zsh.sh

# Omarchy environment (Linux only)
if [[ -d "$HOME/.local/share/omarchy" ]]; then
  export OMARCHY_PATH=$HOME/.local/share/omarchy
  export PATH=$OMARCHY_PATH/bin:$PATH:$HOME/.local/bin
  source "$OMARCHY_PATH/default/bash/aliases"
  for f in "$OMARCHY_PATH"/default/bash/fns/*; do source "$f"; done
else
  export PATH=$PATH:$HOME/.local/bin
fi

export SUDO_EDITOR="$EDITOR"
export BAT_THEME=ansi
export MANROFFOPT="-c"
export MANPAGER="sh -c 'col -bx | bat -l man -p'"

# env (uv, mise, etc.)
[[ -f "$HOME/.local/bin/env" ]] && . "$HOME/.local/bin/env"

# Homebrew (Apple Silicon, Intel Mac, or Linuxbrew)
for brew_bin in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
  if [[ -x "$brew_bin" ]]; then
    eval "$("$brew_bin" shellenv zsh)"
    break
  fi
done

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

if command -v fzf &> /dev/null && command -v brew &> /dev/null; then
  source "$(brew --prefix)/opt/fzf/shell/completion.zsh" 2>/dev/null
  source "$(brew --prefix)/opt/fzf/shell/key-bindings.zsh" 2>/dev/null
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
if command -v brew &> /dev/null; then
  source "$(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh" 2>/dev/null
  source "$(brew --prefix)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" 2>/dev/null
fi
