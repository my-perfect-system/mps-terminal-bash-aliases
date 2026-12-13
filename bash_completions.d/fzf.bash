#!/bin/bash
# shellcheck disable=SC2034,SC2207

# Completions for the fzf aliases (mps aliases repo .bashrc_alias_fzf) —
# argument-taking entries only; the fzf-driven pickers (fzf-find-*) take no
# arguments and need no completion.

_get_fzf_appimages() {
    find ~/.local/bin -maxdepth 1 -type f -name "*.AppImage"
}
_complete_fzf_appimages() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    COMPREPLY=($(compgen -W "$(_get_fzf_appimages)" -- "$cur"))
}

complete -F _complete_fzf_appimages fzf-run-appimage