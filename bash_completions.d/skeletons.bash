#!/bin/bash
# shellcheck disable=SC2034,SC2207

# Completions for the skeleton helpers (mps aliases repo .bashrc_alias_skeletons).
# skel-cp takes a template NAME first, then a destination path.

_complete_skel_cp() {
    local cur prev skeleton_dir templates
    COMPREPLY=()
    cur="${COMP_WORDS[COMP_CWORD]}"
    prev="${COMP_WORDS[COMP_CWORD-1]}"
    skeleton_dir="$HOME/.config/skeletons"

    case "$prev" in
        -n)
            [[ -d $skeleton_dir ]] && COMPREPLY=($(compgen -W "$(ls "$skeleton_dir")" -- "$cur"))
            return 0
            ;;
        -d)
            COMPREPLY=($(compgen -d -- "$cur"))
            return 0
            ;;
    esac

    if [[ "$cur" == -* ]]; then
        COMPREPLY=($(compgen -W "-n -d" -- "$cur"))
        return 0
    fi

    # First positional word: a template name from the skeletons dir
    if [[ "$COMP_CWORD" -eq 1 && -d $skeleton_dir ]]; then
        COMPREPLY=($(compgen -W "$(ls "$skeleton_dir")" -- "$cur"))
    else
        COMPREPLY=($(compgen -d -- "$cur")) # destination is a path
    fi
}

_complete_new_skeleton() {
    local cur prev args
    COMPREPLY=()
    cur="${COMP_WORDS[COMP_CWORD]}"
    prev="${COMP_WORDS[COMP_CWORD-1]}"

    args="${COMP_WORDS[@]:1}"

    case "$prev" in
        -a)
            # Complete action list: ls, cp
            local actions="ls cp"
            COMPREPLY=($(compgen -W "$actions" -- "$cur"))
            return 0
            ;;
        -n)
            # Complete template names from ~/.config/skeletons
            local skeleton_dir="$HOME/.config/skeletons"
            if [ -d "$skeleton_dir" ]; then
                # List files and folders in the skeletons directory
                local templates=$(ls "$skeleton_dir")
                COMPREPLY=($(compgen -W "$templates" -- "$cur"))
            fi
            return 0
            ;;
        -d)
            # Complete destination paths using default file completion
            COMPREPLY=($(compgen -d -- "$cur"))
            return 0
            ;;
    esac

    # Default behavior: If we are typing a flag (like -a or -n), suggest the flags themselves
    if [[ "$cur" == -* ]]; then
        local flags="-a -n -d"
        COMPREPLY=($(compgen -W "$flags" -- "$cur"))
    fi
}

complete -F _complete_skel_cp skel-cp
complete -F _complete_new_skeleton new-skeleton.bash