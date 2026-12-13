#!/bin/bash
# shellcheck disable=SC2034,SC2207

# Completions for the lmstudio aliases (mps aliases repo .bashrc_alias_lmstudio):
# model ids from `lms ls` for load/unload. lmll/lmps take no argument.

_get_lmstudio_models() {
    # First column of `lms ls` — falls back to nothing if lms or the
    # LM Studio server is unavailable.
    lms ls 2>/dev/null | awk '{print $1}' | sort -u
}

_complete_lmstudio_models() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    COMPREPLY=($(compgen -W "$(_get_lmstudio_models)" -- "$cur"))
}

complete -F _complete_lmstudio_models lmup lmdown