#!/usr/bin/env bash
# auto-handoff plugin statusline
# Writes context % to /tmp/claude-context-pct for the auto-handoff hook.
# If CLAUDE_STATUSLINE_DELEGATE is set, delegates display to that script.
# Otherwise renders: model name, token progress bar, usage %, session reset timer.

input=$(cat)

# Extract context % and write for hook to read
used_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
[ -n "$used_pct" ] && printf "%.0f" "$used_pct" > /tmp/claude-context-pct

# Delegate display to existing statusline if configured
if [ -n "$CLAUDE_STATUSLINE_DELEGATE" ] && [ -f "$CLAUDE_STATUSLINE_DELEGATE" ]; then
  echo "$input" | bash "$CLAUDE_STATUSLINE_DELEGATE"
  exit 0
fi

# Built-in display
model=$(echo "$input" | jq -r '.model.display_name // "Claude"')

build_bar() {
  local pct="$1" width=20
  local filled=$(printf "%.0f" "$(echo "$pct * $width / 100" | bc -l 2>/dev/null || echo 0)")
  local empty=$((width - filled))
  local bar="" i
  for ((i=0; i<filled; i++)); do bar="${bar}█"; done
  for ((i=0; i<empty; i++)); do bar="${bar}░"; done
  echo "$bar"
}

build_reset_countdown() {
  local resets_at
  resets_at=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')
  [ -z "$resets_at" ] && return
  local now diff hours mins
  now=$(date +%s)
  diff=$(( resets_at - now ))
  [ "$diff" -le 0 ] && return
  hours=$(( diff / 3600 ))
  mins=$(( (diff % 3600) / 60 ))
  [ "$hours" -gt 0 ] && printf "↻ %dh%02dm" "$hours" "$mins" || printf "↻ %dm" "$mins"
}

reset_str=$(build_reset_countdown)

if [ -n "$used_pct" ]; then
  bar=$(build_bar "$used_pct")
  used_int=$(printf "%.0f" "$used_pct")
  if   [ "$used_int" -ge 80 ]; then color="\033[31m"
  elif [ "$used_int" -ge 50 ]; then color="\033[33m"
  else                               color="\033[32m"
  fi
  reset="\033[0m"
  if [ -n "$reset_str" ]; then
    printf "${color}%s${reset}  [%s] %s%%  %s" "$model" "$bar" "$used_int" "$reset_str"
  else
    printf "${color}%s${reset}  [%s] %s%%" "$model" "$bar" "$used_int"
  fi
else
  if [ -n "$reset_str" ]; then
    printf "%s  [····················] --  %s" "$model" "$reset_str"
  else
    printf "%s  [····················] --" "$model"
  fi
fi
