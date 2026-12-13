#!/usr/bin/env bash
# Deploy mps-terminal-bash-aliases to /etc/bash_aliases.d (system-wide). Idempotent.
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="/etc/bash_aliases.d"
ALIASES_SRC="${SRC}/bash_aliases.d"
DEST_COMPLETIONS="/etc/bash_completions.d"
COMPLETIONS_SRC="${SRC}/bash_completions.d"

SUDO=""
[[ ${EUID} -eq 0 ]] || SUDO="sudo"

${SUDO} install -d -m 0755 "${DEST}"
for f in "${ALIASES_SRC}"/.bashrc_alias_*; do
  [[ -e "${f}" ]] || continue
  ${SUDO} install -m 0644 "${f}" "${DEST}/$(basename "${f}")"
done

# Optional bash completions folder — sourced by ~/.config/bashrc/.bashrc
# after the bash-completion core (sibling repo mps-terminal-bash).
if [[ -d "${COMPLETIONS_SRC}" ]]; then
  ${SUDO} install -d -m 0755 "${DEST_COMPLETIONS}"
  for f in "${COMPLETIONS_SRC}"/.bashrc_completion_*; do
    [[ -e "${f}" ]] || continue
    ${SUDO} install -m 0644 "${f}" "${DEST_COMPLETIONS}/$(basename "${f}")"
  done
fi

echo "mps-terminal-bash-aliases installed to ${DEST} (completions: ${DEST_COMPLETIONS}). Run: exec bash"