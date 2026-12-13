#!/bin/bash
# shellcheck disable=SC2034,SC2207

# Completions for the mps-play aliases (mps aliases repo → mps-terminal-scripts
# ansible-play.bash → the playbook-example Justfile targets). Argument order:
# mps-play takes the INVENTORY first, then the playbook name, then
# ansible-playbook passthrough args; mps-play-home / mps-play-srv pin the
# inventory and take the playbook first. Playbook and inventory names are
# offered live from the resolved playbook-example repo.
# Deployed to /etc/bash_completion.d (Fedora/Debian default) — auto-sourced
# by the bash-completion core compat mechanism (non-dot names only).

# Resolve the playbook-example repo exactly like ansible-play.bash does.
_mps_play_repo() {
    local repo="${MPS_ANSIBLE_REPO_DIR:-}"
    if [[ -n "$repo" && -d "$repo" ]]; then
        printf '%s' "$repo"
        return 0
    fi
    local base
    for base in "${MPS_REPO_BASE:-/srv/repo/github}" /data/disks/*/repo/github "${HOME}/repo/github"; do
        if [[ -d "$base/my-perfect-system-ansible/playbook-example" ]]; then
            printf '%s' "$base/my-perfect-system-ansible/playbook-example"
            return 0
        fi
    done
    return 1
}

_mps_play_complete() {
    local cur prev first cmd repo inventories playbooks
    local flags="--limit --check --syntax-check --diff --tags --skip-tags --start-at-task --list-hosts -K"
    COMPREPLY=()
    cur="${COMP_WORDS[COMP_CWORD]}"
    prev="${COMP_WORDS[COMP_CWORD-1]}"
    first="${COMP_WORDS[1]}"
    cmd="${COMP_WORDS[0]}"

    # Flags that take a value — complete nothing, let the user type it.
    case "$prev" in
        --limit | --tags | --skip-tags | --start-at-task) return 0 ;;
    esac

    repo="$(_mps_play_repo)" || return 0
    inventories=$(cd "$repo/inventories" 2>/dev/null && find . -mindepth 1 -maxdepth 1 -type d | sed 's|^\./||' | tr '\n' ' ')
    playbooks=$(cd "$repo/playbooks" 2>/dev/null && find . -mindepth 1 -maxdepth 1 -name '*.yml' | sed 's|^\./||; s|\.yml$||' | tr '\n' ' ')

    case "$cmd" in
        mps-play | ansible-play.bash)
            case "$COMP_CWORD" in
                1) COMPREPLY=($(compgen -W "$inventories $playbooks" -- "$cur")) ;;
                2)
                    if [[ "$inventories" == *" $first "* || "$inventories" == "$first "* ]]; then
                        COMPREPLY=($(compgen -W "$playbooks" -- "$cur")) # inventory was first → playbook now
                    else
                        COMPREPLY=($(compgen -W "$flags" -- "$cur")) # playbook was first → ansible args
                    fi
                    ;;
                *) COMPREPLY=($(compgen -W "$flags" -- "$cur")) ;;
            esac
            ;;
        mps-play-home | mps-play-srv)
            if [[ "$COMP_CWORD" -eq 1 ]]; then
                COMPREPLY=($(compgen -W "$playbooks" -- "$cur"))
            else
                COMPREPLY=($(compgen -W "$flags" -- "$cur"))
            fi
            ;;
    esac
}

complete -F _mps_play_complete mps-play mps-play-home mps-play-srv ansible-play.bash