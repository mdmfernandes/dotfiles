#!/bin/env bash
# Claude Code status line in the shell's colours: the repo line comes from
# starship itself, the session line uses the same ANSI palette.

input="$(cat)"

if ! command -v jq >/dev/null; then
    echo -e '\e[31m`jq` is not installed and is required\e[0m'
    exit 0
fi

cwd="$(jq -r '.workspace.current_dir // .cwd // empty' <<<"$input")"

# Line 1: same modules, config and colours as the shell prompt, plus lines changed
if command -v starship >/dev/null && cd "${cwd:-.}" 2>/dev/null; then
    for m in directory git_branch git_status; do
        STARSHIP_SHELL= starship module "$m"
    done
    printf '\e[90m|\e[0m ' # starship modules already end in a space
fi
jq -r '"\u001b[32m+\(.cost.total_lines_added // 0)\u001b[0m \u001b[31m-\(.cost.total_lines_removed // 0)\u001b[0m"' <<<"$input"

# Line 2: model, context, rate limits, session time
jq -rj '
  def c(code; s): "\u001b[\(code)m\(s)\u001b[0m";
  def sep: c("90"; " | ");
  def tok: (. // 0) as $n
    | if $n >= 1000000 then "\($n / 100000 | floor / 10)M"
      elif $n >= 1000 then "\($n / 100 | floor / 10)k"
      else "\($n)" end;
  # green, yellow, red by how full it is, like the disk module in the prompt
  def level: if . >= 75 then "31" elif . >= 50 then "33" else "32" end;
  def bar: ((. // 0) / 10 | round) as $f
    | ([range($f)] | map("▪") | add // "") + ([range(10 - $f)] | map("·") | add // "");
  def reset: (. // 0) - now | floor
    | if . <= 0 then ""
      elif . >= 86400 then " ↻\(. / 86400 | floor)d"
      elif . >= 3600 then " ↻\(. / 3600 | floor)h\(. % 3600 / 60 | floor)m"
      else " ↻\(. / 60 | floor)m" end;
  def limit(name): (.used_percentage // 0) as $u
    | "\(name) " + c($u | level; $u | bar) + c("90"; .resets_at | reset);
  def dur: (. // 0) / 1000 | floor
    | if . < 60 then "\(.)s"
      elif . < 3600 then "\(. / 60 | floor)m"
      else "\(. / 3600 | floor)h\(. % 3600 / 60 | floor)m" end;
  (.context_window.used_percentage // 0 | floor) as $p
  | ($p | level) as $pc
  | c("1;35"; .model.display_name // "") + (if .thinking.enabled then c("90"; "@\(.effort.level)") else "" end)
  + sep + c($pc; .context_window.total_input_tokens | tok) + "/\(.context_window.context_window_size | tok)"
  + (if .output_style.name and .output_style.name != "default" then sep + c("34"; .output_style.name) else "" end)
  # rate limits are missing before the first reply and on accounts without them
  + (if .rate_limits.five_hour.used_percentage then sep + (.rate_limits.five_hour | limit("5h")) else "" end)
  + (if .rate_limits.seven_day.used_percentage then sep + (.rate_limits.seven_day | limit("7d")) else "" end)
  + sep + "󱎫 " + (.cost.total_duration_ms | dur)
  + (if .cost.total_cost_usd then sep + "󰄔 " + (.cost.total_cost_usd * 100 | round | tostring | if length < 3 then "00" + . | .[-3:] else . end | .[:-2] + "." + .[-2:]) else "" end)
' <<<"$input"
