#!/bin/bash
# shellcheck disable=SC2034,SC2207

# Completions for the git aliases (mps aliases repo .bashrc_alias_git):
# ga (git add) completes modified + untracked paths, gd (git diff) the
# modified ones. The other aliases take no dynamic argument.

_get_git_add_candidates() {
    git status --porcelain 2>/dev/null | awk '{print $NF}'
}
_get_git_diff_candidates() {
    {
        git diff --name-only 2>/dev/null
        git diff --cached --name-only 2>/dev/null
    } | sort -u
}

_complete_git_add() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    COMPREPLY=($(compgen -W "$(_get_git_add_candidates)" -- "$cur"))
}
_complete_git_diff() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    COMPREPLY=($(compgen -W "$(_get_git_diff_candidates)" -- "$cur"))
}

complete -o bashdefault -o default -F _complete_git_add ga
complete -o bashdefault -o default -F _complete_git_diff gd