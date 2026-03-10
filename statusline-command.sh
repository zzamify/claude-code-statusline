#!/usr/bin/env bash
input=$(cat)
cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd')
used_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
input_tokens=$(echo "$input" | jq -r '.context_window.total_input_tokens // empty')
output_tokens=$(echo "$input" | jq -r '.context_window.total_output_tokens // empty')

# Build context string
if [ -n "$used_pct" ]; then
  used_int=$(printf '%.0f' "$used_pct")
  if [ -n "$input_tokens" ] && [ -n "$output_tokens" ]; then
    ctx_str=$(printf '%d%% (%dk in / %dk out)' "$used_int" "$(( input_tokens / 1000 ))" "$(( output_tokens / 1000 ))")
  elif [ -n "$input_tokens" ]; then
    ctx_str=$(printf '%d%% (%dk in)' "$used_int" "$(( input_tokens / 1000 ))")
  else
    ctx_str=$(printf '%d%%' "$used_int")
  fi

  # Color: green <50%, yellow 50-80%, red >80%
  if [ "$used_int" -ge 80 ]; then
    ctx_color='\033[01;31m'
  elif [ "$used_int" -ge 50 ]; then
    ctx_color='\033[01;33m'
  else
    ctx_color='\033[01;32m'
  fi

  printf '\033[01;32m%s@%s\033[00m:\033[01;34m%s\033[00m  %bctx:%s\033[00m' \
    "$(whoami)" "$(hostname -s)" "$cwd" "$ctx_color" "$ctx_str"
else
  printf '\033[01;32m%s@%s\033[00m:\033[01;34m%s\033[00m' "$(whoami)" "$(hostname -s)" "$cwd"
fi
