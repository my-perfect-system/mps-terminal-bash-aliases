#!/bin/bash

# Query the live registry only for target arguments. Don't change the shell's AGENTS.
_herdr_completion_targets() {
    [[ ${HERDR_ENV:-} == 1 ]] || return 0
    herdr agent list 2>/dev/null | jq -r --arg action "$1" --arg self "${HERDR_PANE_ID:-}" '
        .result.agents[] |
        if $action == "stop" then select(.pane_id != $self) | .name // empty
        else (.name // empty), .pane_id end
    ' 2>/dev/null
}

_herdr_agent_completions() {
    local cur prev cword action arg candidate line flags='' first=1
    local -a words choices=() directions=(left right up down l r u d)
    COMPREPLY=()
    # Bash splits pane IDs and model tags at colons. Reassemble them with
    # bash-completion when available, including for arguments after the ID.
    if declare -F _get_comp_words_by_ref >/dev/null && [[ -n ${COMP_LINE:-} ]]; then
        _get_comp_words_by_ref -n : cur prev words cword
    else
        words=("${COMP_WORDS[@]}")
        cword=$COMP_CWORD
        cur=${words[cword]}
        prev=${words[cword-1]}
    fi

    case ${words[0]} in
        herdr_agent)
            action=${words[1]}
            arg=$((cword - 1))
            ;;
        herdr_split) action='split'; arg=$cword ;;
        *) action=${words[0]#herdr_agent_}; arg=$cword ;;
    esac

    if [[ $prev == --json ]] && ! [[ $action == prompt && $arg == 3 ]]; then
        return 0
    fi
    case $action:$arg in
        *:0) choices=(start stop id status list sync prompt wait read focus send-keys help -h --help) ;;
        split:1|start:4) choices=("${directions[@]}") ;;
        start:2)
            # The installed CLI lists supported kinds in its agent usage text.
            if [[ ${HERDR_ENV:-} == 1 ]]; then
                while IFS= read -r line; do
                    if [[ $line == *'kinds: '* ]]; then
                        IFS='|' read -ra choices <<<"${line#*kinds: }"
                        break
                    fi
                done < <(herdr agent 2>&1)
            fi
            ;;
        start:3)
            choices=('""')
            if [[ $prev == omp || $prev == '""' || $prev == "''" ]]; then
                choices+=("${HERDR_OMP_MODEL:-hf.co/unsloth/Qwen3.5-9B-GGUF:Q4_K_M}")
            fi
            ;;
        list:1|status:2|focus:2) choices=(--json) ;;
        id:1|status:1|prompt:1|wait:1|read:1|focus:1|send-keys:1|stop:1)
            if [[ $cur != -* ]]; then
                mapfile -t choices < <(_herdr_completion_targets "$action")
            fi
            if [[ $action == stop ]]; then choices+=(--keep-pane --exit-command); fi
            if [[ $action == status ]]; then choices+=(--json); fi
            ;;
        stop:*)
            if [[ $prev != --exit-command ]]; then choices=(--keep-pane --exit-command); fi
            ;;
        prompt:2) ;; # Free-form prompt text.
        prompt:*|wait:*)
            case $prev in
                --until) choices=(idle working blocked 'done' unknown) ;;
                --timeout) ;; # Milliseconds.
                *)
                    choices=(--until --timeout --json)
                    if [[ $action == prompt ]]; then choices+=(--wait); fi
                    ;;
            esac
            ;;
        read:*)
            case $prev in
                --source) choices=(visible recent recent-unwrapped detection) ;;
                --format) choices=(text ansi) ;;
                --lines) ;; # Row count.
                *) choices=(--source --lines --format --ansi) ;;
            esac
            ;;
        send-keys:*)
            choices=(enter esc tab backspace up down left right ctrl+c ctrl+d)
            if (( arg > 2 )); then choices+=(--json); fi
            ;;
    esac

    # Ignore the prompt itself, which may contain option names.
    if [[ $action == prompt ]]; then first=4; fi
    if (( cword > first )); then flags=" ${words[*]:first:cword-first} "; fi
    for candidate in "${choices[@]}"; do
        [[ $candidate == "$cur"* ]] || continue
        case $candidate in
            --until) ;; # Repeatable.
            --format|--ansi) [[ $flags == *' --format '* || $flags == *' --ansi '* ]] && continue ;;
            --*) [[ $flags == *" $candidate "* ]] && continue ;;
        esac
        COMPREPLY+=("$candidate")
    done
    if [[ $cur == *:* ]] && declare -F __ltrim_colon_completions >/dev/null; then
        __ltrim_colon_completions "$cur"
    fi
}
complete -F _herdr_agent_completions herdr_agent herdr_agent_start herdr_agent_stop herdr_agent_id herdr_split
