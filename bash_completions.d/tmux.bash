#!/bin/bash
# shellcheck disable=SC2034,SC2207

# Completions for the tmux aliases (mps aliases repo .bashrc_alias_tmux):
# live session names for attach/kill, tmuxinator project names for the
# tx* aliases. tns (new session) takes a free name — no completion.

_get_tmux_sessions() {
    tmux ls -F '#S' 2>/dev/null
}
_get_tmuxinator_projects() {
    local dir="${TMUXINATOR_CONFIG:-$HOME/.config/tmuxinator}"
    find "$dir" -maxdepth 1 -type f -name '*.yml' 2>/dev/null | while read -r f; do
        basename "$f" .yml
    done
}

_complete_tmux_sessions() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    COMPREPLY=($(compgen -W "$(_get_tmux_sessions)" -- "$cur"))
}
_complete_tmuxinator_projects() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    COMPREPLY=($(compgen -W "$(_get_tmuxinator_projects)" -- "$cur"))
}

complete -F _complete_tmux_sessions tas tkss
complete -F _complete_tmuxinator_projects txo txs txp