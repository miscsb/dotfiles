#!/usr/bin/env bash
set -euo pipefail

session="${1:-tmux}"
window="${2:-}"
clock="${3:-}"
width="${4:-80}"

if ! [[ "$width" =~ ^[0-9]+$ ]] || [ "$width" -lt 20 ]; then
  width=80
fi

left=" $session "
center=" $window "
right=" $clock "

strip_tmux_styles() {
  printf '%s' "$1" | sed 's/#\[[^]]*\]//g'
}

visible_len() {
  strip_tmux_styles "$1" | wc -c | tr -d ' '
}

lerp() {
  local start="$1"
  local end="$2"
  local index="$3"
  local max="$4"

  if [ "$max" -le 1 ]; then
    printf '%d' "$start"
  else
    printf '%d' $((start + (end - start) * index / (max - 1)))
  fi
}

hex() {
  printf '#%02x%02x%02x' "$1" "$2" "$3"
}

gradient_bg() {
  local index="$1"
  local max="$2"
  local midpoint=$((max / 2))
  local r g b

  if [ "$index" -le "$midpoint" ]; then
    r="$(lerp 209 134 "$index" "$((midpoint + 1))")"
    g="$(lerp 107 168 "$index" "$((midpoint + 1))")"
    b="$(lerp 165 231 "$index" "$((midpoint + 1))")"
  else
    r="$(lerp 134  95 "$((index - midpoint))" "$((max - midpoint))")"
    g="$(lerp 168 251 "$((index - midpoint))" "$((max - midpoint))")"
    b="$(lerp 231 241 "$((index - midpoint))" "$((max - midpoint))")"
  fi

  hex "$r" "$g" "$b"
}

left_len="$(visible_len "$left")"
center_len="$(visible_len "$center")"
right_len="$(visible_len "$right")"

center_start=$(((width - center_len) / 2))
right_start=$((width - right_len))

line=""
pos=0
while [ "$pos" -lt "$width" ]; do
  char=" "
  fg="#ffffff"
  attrs=""

  if [ "$pos" -lt "$left_len" ]; then
    char="${left:$pos:1}"
    attrs=",bold"
  elif [ "$pos" -ge "$center_start" ] && [ "$pos" -lt $((center_start + center_len)) ]; then
    char="${center:$((pos - center_start)):1}"
    attrs=",bold"
  elif [ "$pos" -ge "$right_start" ]; then
    char="${right:$((pos - right_start)):1}"
    fg="#1f2430"
    attrs=",bold"
  fi

  line+="#[fg=${fg},bg=$(gradient_bg "$pos" "$width")${attrs}]${char}"
  pos=$((pos + 1))
done

printf '%s' "$line"
