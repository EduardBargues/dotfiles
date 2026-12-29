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

# Rate-limit usage: five-hour session and seven-day week. Number white below 75%, yellow from 75%;
# the % sign is always gray. Shows "?" when the field is absent (e.g. no subscription data).
# Args: used_percentage, resets_at (epoch seconds), unit ("min" or "h").
usage_seg() {
  local v="$1" reset="$2" unit="$3" num color rem resets_in=""
  if [[ "$v" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
    num=$(printf '%.0f' "$v")
    if [ "$num" -ge 90 ]; then color="$RED"; elif [ "$num" -ge 75 ]; then color="$YELLOW"; else color="$WHITE"; fi
    if [[ "$reset" =~ ^[0-9]+$ ]]; then
      rem=$(( reset - $(date +%s) ))
      [ "$rem" -lt 0 ] && rem=0
      if [ "$unit" = "min" ]; then
        resets_in="$(( (rem + 59) / 60 ))min"
      else
        resets_in="$(( (rem + 3599) / 3600 ))h"
      fi
    else
      resets_in="?"
    fi
    printf '%s%s%s%s%%%s %s(%s)%s' "$color" "$num" "$RESET" "$GRAY" "$RESET" "$GRAY" "$resets_in" "$RESET"
  else
    printf '%s?%%%s' "$GRAY" "$RESET"
  fi
}
IFS=$'\t' read -r sess_pct sess_reset week_pct week_reset < <(
  printf '%s' "$input" | jq -r '
    [ (.rate_limits.five_hour.used_percentage // ""),
      (.rate_limits.five_hour.resets_at // ""),
      (.rate_limits.seven_day.used_percentage // ""),
      (.rate_limits.seven_day.resets_at // "") ] | @tsv'
)
line="${line} ${GRAY}|${RESET} $(usage_seg "$sess_pct" "$sess_reset" min) ${GRAY}|${RESET} $(usage_seg "$week_pct" "$week_reset" h)"

printf '%s' "$line"
