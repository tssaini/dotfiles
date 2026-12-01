#!/usr/bin/env bash
# Fuzzy cheatsheet. Data lives in cheats.tsv next to this script:
#   program <TAB> command name <TAB> keys <TAB> description
set -euo pipefail

SELF="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$(basename "${BASH_SOURCE[0]}")"
DATA="${CHEATSHEET_DATA:-$(dirname "$SELF")/cheats.tsv}"

[[ -r $DATA ]] || { echo "cheatsheet: cannot read $DATA" >&2; exit 1; }

# Emit only real entries, so fzf's {n} index lines up with the data.
records() {
  grep -v $'^[[:space:]]*#' "$DATA" | grep -v $'^[[:space:]]*$'
}

# --describe N: render the preview pane for the Nth entry (0-based).
if [[ ${1:-} == --describe ]]; then
  width=$(( ${FZF_PREVIEW_COLUMNS:-70} - 2 ))
  (( width > 20 )) || width=20
  records | awk -F'\t' -v idx="$2" -v w="$width" '
    NR == idx + 1 {
      printf "\033[1;36m%s\033[0m  \033[1m%s\033[0m\n", $1, $2
      printf "\033[33m%s\033[0m\n\n", $3
      gsub(/\\n/, "\n", $4)
      print $4
    }
  ' | fold -s -w "$width"
  exit 0
fi

# --copy N: put the Nth entry's keys on the clipboard.
if [[ ${1:-} == --copy ]]; then
  keys=$(records | awk -F'\t' -v idx="$2" 'NR == idx + 1 { print $3 }')
  if command -v pbcopy >/dev/null 2>&1; then
    printf '%s' "$keys" | pbcopy
    printf 'copied: %s\n' "$keys"
  else
    printf '%s\n' "$keys"
  fi
  exit 0
fi

# Column-aligned display lines, widths derived from the data.
list() {
  records | awk -F'\t' '
    { rows[NR] = $0
      if (length($1) > w1) w1 = length($1)
      if (length($2) > w2) w2 = length($2) }
    END {
      for (i = 1; i <= NR; i++) {
        split(rows[i], f, "\t")
        printf "\033[36m%-*s\033[0m  %-*s  \033[33m%s\033[0m\n", w1, f[1], w2, f[2], f[3]
      }
    }
  '
}

list | fzf \
  --ansi \
  --height=100% \
  --no-sort \
  --layout=reverse \
  --border=rounded \
  --border-label=' cheatsheet ' \
  --prompt='  ' \
  --info=inline \
  --header=$'enter: copy keys   esc: quit\n' \
  --preview "$SELF --describe {n}" \
  --preview-window='down,45%,wrap,border-top' \
  --bind "enter:become($SELF --copy {n})"
