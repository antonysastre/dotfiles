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

# Key bindings
bindkey "^[[1;3C" forward-word      # Option+Right
bindkey "^[[1;3D" backward-word     # Option+Left
bindkey "^[[A" history-search-backward  # Up arrow: search history matching current input
bindkey "^[[B" history-search-forward   # Down arrow: search history matching current input

# History substring search (type text, then up/down to find matching history)
if (( $+commands[brew] )); then
    history_plugin="$(brew --prefix)/share/zsh-history-substring-search/zsh-history-substring-search.zsh"
    if [[ -r "$history_plugin" ]]; then
        source "$history_plugin"
        bindkey "^[[A" history-substring-search-up
        bindkey "^[[B" history-substring-search-down
    fi
    unset history_plugin
fi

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

# Local/private config (not tracked in repo)
[ -f ~/.localrc ] && source ~/.localrc
