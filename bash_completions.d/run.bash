#!/bin/bash
# shellcheck disable=SC2034,SC2207

# Completions for the appimage runner aliases (mps aliases repo
# .bashrc_alias_run) — argument-taking entries only.

_get_run_appimages() {
    find ~/.local/bin -maxdepth 1 -type f -name "*.AppImage"
}
_complete_run_appimages() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    COMPREPLY=($(compgen -W "$(_get_run_appimages)" -- "$cur"))
}

complete -F _complete_run_appimages run_appimage