#!/bin/bash
# shellcheck disable=SC2034,SC2207

# Completions for the docker aliases (mps aliases repo .bashrc_alias_docker)
# — extracted from the alias file. Deployed to /etc/bash_completion.d
# (Fedora/Debian default) and auto-sourced by the bash-completion core
# compat mechanism (non-dot names only).

_get_docker_containers() {
    docker ps --format '{{.Names}}'
}
_get_docker_images() {
    docker images --format '{{.Repository}}:{{.Tag}}'
}
_complete_docker_containers() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    COMPREPLY=( $(compgen -W "$(_get_docker_containers)" -- "$cur") )
}
_complete_docker_images() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    COMPREPLY=( $(compgen -W "$(_get_docker_images)" -- "$cur") )
}

complete -F _complete_docker_containers dexec
complete -F _complete_docker_containers dstop
complete -F _complete_docker_containers dkill
complete -F _complete_docker_containers drm
complete -F _complete_docker_containers dbash
complete -F _complete_docker_containers dsh
complete -F _complete_docker_containers dip
complete -F _complete_docker_containers dips
complete -F _complete_docker_containers dlogs
complete -F _complete_docker_containers dcup
complete -F _complete_docker_containers dcupd
complete -F _complete_docker_containers dcdown
complete -F _complete_docker_containers dcre
complete -F _complete_docker_images dirm
complete -F _complete_docker_images dia
complete -F _complete_docker_images diatagged