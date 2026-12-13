#!/bin/bash
# shellcheck disable=SC2034

# Placeholder bash completion — mps-terminal-bash-aliases bash_completions.d.
# Every *.bash file in this folder deploys to /etc/bash_completion.d (the
# Fedora/Debian default) and is sourced by the bash-completion core itself
# (compat mechanism) — AFTER the core helpers, so _comp_* functions are
# available. Keep names WITHOUT a leading dot: the compat glob skips
# dotfiles. Replace with real completions: one function + one
# `complete -F <fn> <cmd>` registration.

# Example placeholder handler — returns nothing, registered on a command
# that does not exist, so it is fully inert. Copy, rename, and fill
# COMPREPLY (see `compgen -W`) for real commands.
_mps_placeholder_completion() {
    COMPREPLY=()
}
complete -F _mps_placeholder_completion mps-placeholder-command