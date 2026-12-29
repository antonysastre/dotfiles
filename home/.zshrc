# Brew
if (( $+commands[brew] )); then
    eval "$(brew shellenv)"
else
    for brew_bin in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
        if [[ -x "$brew_bin" ]]; then
            eval "$("$brew_bin" shellenv)"
            break
        fi
    done
    unset brew_bin
fi

# Path
export PATH="$HOME/.local/bin:$PATH"

# Ghostty shell integration (manual fallback). Ghostty launches the shell via
# `/usr/bin/login ... exec -l /bin/zsh`, so its automatic injection doesn't run
# (ZDOTDIR stays unset, no OSC 7 cwd reporting -> new tabs/splits lose the cwd).
if [[ -n "$GHOSTTY_RESOURCES_DIR" && -r "$GHOSTTY_RESOURCES_DIR/shell-integration/zsh/ghostty-integration" ]]; then
    builtin source "$GHOSTTY_RESOURCES_DIR"/shell-integration/zsh/ghostty-integration
fi

# Editor
export EDITOR="zed"

# Language
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8

# Mise (manages Ruby, Node, Python runtimes)
if (( $+commands[mise] )); then
    eval "$(mise activate zsh)"
fi

# Completions
autoload -Uz compinit
if [[ -n ${HOME}/.zcompdump(#qNmh+24) ]]; then
    compinit
else
    compinit -C
fi

HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000
setopt INC_APPEND_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS

bindkey "^[[1;3C" forward-word
bindkey "^[[1;3D" backward-word

autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
history_up=up-line-or-beginning-search
history_down=down-line-or-beginning-search

if (( $+commands[brew] )); then
    history_plugin="$(brew --prefix)/share/zsh-history-substring-search/zsh-history-substring-search.zsh"
    if [[ -r "$history_plugin" ]]; then
        HISTORY_SUBSTRING_SEARCH_PREFIXED=1
        HISTORY_SUBSTRING_SEARCH_ENSURE_UNIQUE=1
        HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_FOUND='bg=#f9e2af,fg=#1e1e2e,bold'
        HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_NOT_FOUND='bg=#f38ba8,fg=#1e1e2e,bold'
        source "$history_plugin"
        history_up=history-substring-search-up
        history_down=history-substring-search-down
    fi
    unset history_plugin
fi

bindkey "^[[A" $history_up
bindkey "^[OA" $history_up
bindkey "^[[B" $history_down
bindkey "^[OB" $history_down
unset history_up history_down

# Starship prompt
if (( $+commands[starship] )); then
    eval "$(starship init zsh)"
fi

# Aliases
[ -f ~/.aliases ] && source ~/.aliases

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

[ -f ~/.config/op/plugins.sh ] && source ~/.config/op/plugins.sh

# Local/private config (not tracked in repo)
[ -f ~/.localrc ] && source ~/.localrc
