#!/bin/bash
# shellcheck disable=SC2034,SC2207

# Completions for the systemctl aliases (mps aliases repo
# .bashrc_alias_systemd): unit names for the verb aliases and the journal.

_get_systemd_units() {
    systemctl list-units --all --no-legend --plain 2>/dev/null | awk '{print $1}'
}

_complete_systemd_units() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    COMPREPLY=($(compgen -W "$(_get_systemd_units)" -- "$cur"))
}

complete -F _complete_systemd_units syss sysup sysdown sysre sysj