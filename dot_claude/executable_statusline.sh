#!/usr/bin/env bash
# Claude Code status line:  <tokens> (<pct>%) | <model> | <effort>
#
#   tokens  : no decimals; >=1000 shown as "40k". White < 120k, yellow 120k-150k, red >= 150k.
#   pct     : context-window usage, no decimals, always gray. Computed from tokens/size so the
#             number and the % can never disagree.
#   model   : white.
#   effort  : white (low), yellow (medium), red (high/xhigh/max). Hidden if the model has none.
#
# Reads the status JSON on stdin (see https://code.claude.com/docs/en/statusline).

input=$(cat)

esc=$'\033'
YELLOW="${esc}[33m"
RED="${esc}[31m"
GRAY="${esc}[90m"
WHITE="${esc}[97m"
RESET="${esc}[0m"

# Pull the four fields as tab-separated values (model/effort may contain spaces, so split on tab).
IFS=$'\t' read -r tokens size model effort < <(
  printf '%s' "$input" | jq -r '
    [ (.context_window.total_input_tokens // 0),
      (.context_window.context_window_size // 0),
      (.model.display_name // "?"),
      (.effort.level // "") ] | @tsv'
)

# Guard against non-numeric / missing numbers.
[[ "$tokens" =~ ^[0-9]+$ ]] || tokens=0
[[ "$size" =~ ^[0-9]+$ ]] || size=0

# Token count: compact to "Nk" above 1000 (rounded to the nearest thousand).
if [ "$tokens" -ge 1000 ]; then
  tok_str="$(( (tokens + 500) / 1000 ))k"
else
  tok_str="$tokens"
fi

# Token colour: white until 120k, yellow until 150k, then red.
if [ "$tokens" -ge 150000 ]; then
  tok_color="$RED"
elif [ "$tokens" -ge 120000 ]; then
  tok_color="$YELLOW"
else
  tok_color="$WHITE"
fi

# Context-window percentage, rounded, derived from tokens/size (always consistent with tok_str).
if [ "$size" -gt 0 ]; then
  pct="$(( (tokens * 100 + size / 2) / size ))%"
else
  pct="?%"
fi

# Effort colour.
case "$effort" in
  medium) eff_color="$YELLOW" ;;
  high | xhigh | max) eff_color="$RED" ;;
  *) eff_color="$WHITE" ;;
esac

line="${tok_color}${tok_str}${RESET} ${GRAY}(${pct})${RESET} ${GRAY}|${RESET} ${WHITE}${model}${RESET}"
if [ -n "$effort" ]; then
  line="${line} ${GRAY}|${RESET} ${eff_color}${effort}${RESET}"
fi
printf '%s' "$line"
