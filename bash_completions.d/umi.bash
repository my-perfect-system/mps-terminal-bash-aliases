#!/bin/bash
# shellcheck disable=SC2034

# umi completion — mode / template / overlays / verbosity.
# Templates and overlays are discovered live from $UMI_WORKDIR/templates/
# (see bash_aliases.d/.bashrc_alias_umi); UMI_WORKDIR may be overridden.
_umi_completions() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    local workdir="${UMI_WORKDIR:-/srv/repo/github/my-perfect-system/mps/mps-services-umi}"
    local d i
    local -a m=()
    case "$COMP_CWORD" in
        1)  # mode
            for i in install boot stop netstart netstop; do
                [[ $i == "$cur"* ]] && m+=("$i")
            done
            ;;
        2)  # template name
            for d in "$workdir"/templates/iso/*/; do
                d="${d%/}"
                [[ "${d##*/}" == "$cur"* ]] && m+=("${d##*/}")
            done
            ;;
        3)  # overlays — comma-separated, "*" for all
            local dir="$workdir/templates/iso/${COMP_WORDS[2]}"
            [[ -d $dir ]] || return 0
            local prefix="" seg="$cur"
            if [[ $cur == *,* ]]; then prefix="${cur%,*},"; seg="${cur##*,}"; fi
            for d in "$dir"/*/; do
                d="${d%/}"
                # skip overlays already typed in the prefix
                [[ "$prefix" == *"${d##*/},"* ]] && continue
                [[ "${d##*/}" == "$seg"* ]] && m+=("$prefix${d##*/}")
            done
            [[ "*" == "$seg"* && "$prefix" != "*" ]] && m+=("$prefix*")
            ;;
        4)  # verbosity — 0=error 1=warn 2=info 3=debug
            for i in 0 1 2 3; do
                [[ $i == "$cur"* ]] && m+=("$i")
            done
            ;;
    esac
    COMPREPLY=( "${m[@]}" )
}
complete -F _umi_completions umi
# umivlan/umidhcp completion — network devices / dnsmasq configs
_umi_net_completions() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    local workdir="${UMI_WORKDIR:-/srv/repo/github/my-perfect-system/mps/mps-services-umi}"
    local d
    local -a m=()
    case "$1" in
        dev)  # network device position
            for d in /sys/class/net/*; do
                d="${d##*/}"
                [[ "$d" == "$cur"* ]] && m+=("$d")
            done
            ;;
        conf)  # dnsmasq config position
            for d in "$workdir"/scripts/*.conf; do
                [[ -e "$d" ]] || continue
                d="${d##*/}"
                [[ "$d" == "$cur"* ]] && m+=("$d")
            done
            ;;
    esac
    COMPREPLY=( "${m[@]}" )
}
_umivlan_completions() {
    [[ "$COMP_CWORD" -eq 1 ]] && _umi_net_completions dev || COMPREPLY=()
}
_umidhcp_completions() {
    case "$COMP_CWORD" in
        1) _umi_net_completions dev ;;
        2) _umi_net_completions conf ;;
        *) COMPREPLY=() ;;
    esac
}
complete -F _umivlan_completions umivlan
complete -F _umidhcp_completions umidhcp
