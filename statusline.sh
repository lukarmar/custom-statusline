#!/bin/bash
input=$(cat)

MODEL=$(echo "$input" | jq -r '.model.display_name')
DIR=$(echo "$input" | jq -r '.workspace.current_dir')
PCT=$(echo "$input" | jq -r '.context_window.used_percentage // 0' | cut -d. -f1)
H5=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty' | cut -d. -f1)
D7=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty' | cut -d. -f1)
WT_JSON=$(echo "$input" | jq -r '.workspace.git_worktree // .worktree.name // empty')

TOK_IN=$(echo "$input" | jq -r '.context_window.total_input_tokens // 0')
TOK_OUT=$(echo "$input" | jq -r '.context_window.total_output_tokens // 0')
TOK=$((TOK_IN + TOK_OUT))

fmt() {
  local n=$1
  if [ "$n" -ge 1000000 ]; then awk -v n="$n" 'BEGIN{printf "%.1fM", n/1000000}'
  elif [ "$n" -ge 1000 ]; then awk -v n="$n" 'BEGIN{printf "%.1fk", n/1000}'
  else printf '%s' "$n"
  fi
}

RESET=$'\033[0m'

icon() {
  local p=$1
  if [ "$p" -ge 85 ]; then printf '\033[31m🔴 %s%%%s' "$p" "$RESET"
  elif [ "$p" -ge 70 ]; then printf '\033[33m🟡 %s%%%s' "$p" "$RESET"
  else printf '\033[32m🟢 %s%%%s' "$p" "$RESET"
  fi
}

WT=""
if [ -n "$WT_JSON" ]; then
  WT="$WT_JSON"
elif [ -d "$DIR" ]; then
  gd=$(git -C "$DIR" rev-parse --git-dir 2>/dev/null)
  gc=$(git -C "$DIR" rev-parse --git-common-dir 2>/dev/null)
  if [ -n "$gd" ] && [ "$(cd "$DIR" && realpath "$gd")" != "$(cd "$DIR" && realpath "$gc")" ]; then
    WT=$(basename "$(git -C "$DIR" rev-parse --show-toplevel)")
  fi
fi

BR=""
[ -d "$DIR" ] && BR=$(git -C "$DIR" symbolic-ref --short -q HEAD 2>/dev/null || git -C "$DIR" rev-parse --short HEAD 2>/dev/null)

OUT="[$MODEL] 📁 ${DIR##*/}"
[ -n "$BR" ] && OUT="$OUT 🔀 $BR"
[ -n "$WT" ] && OUT="$OUT 🌿 $WT"
OUT="$OUT | ctx ${PCT}% | 🪙 $(fmt "$TOK") tokens"
[ -n "$H5" ] && OUT="$OUT | 5h $(icon "$H5")"
[ -n "$D7" ] && OUT="$OUT | 7d $(icon "$D7")"

printf '%s\n' "$OUT"
