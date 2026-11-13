#!/usr/bin/env bash
# Hyprland Screenshot Tool (ASCII Style)
# Dependency: grim, slurp, hyprctl, wl-copy, jq
#
# Usage:
#   screenshot.sh            -> rofi menu, save to SCREENSHOT_DIR + copy
#   screenshot.sh "<option>" -> direct shortcut, copy to clipboard only

# ========================
# Config Section
# ========================
SCREENSHOT_DIR="$HOME/Pictures/Screenshots"
FILENAME="screenshot_$(date +%Y-%m-%d_%H-%M-%S).png"
FULL_PATH="${SCREENSHOT_DIR}/${FILENAME}"
THEME="$HOME/.config/rofi/themes/style-1.rasi"

# ========================
# UI Elements
# ========================
prompt="${SCREENSHOT_DIR/#$HOME/\~}"

options=(
  "[FULL]   fullscreen"
  "[AREA]   select area"
  "[ACTIVE] active window"
  "[PICK]   window picker"
  "[5SEC]   delay 5s"
  "[10SEC]  delay 10s"
)

# ========================
# Notification Functions
# ========================
notify() {
  notify-send -a "Screenshot" "$1" "$2" -t 2000
}

countdown() {
  for ((i=$1; i>0; i--)); do
    notify "[SHOT]" "Taking shot in $i seconds..."
    sleep 1
  done
}

# ========================
# Geometry Functions
# ========================
# Each prints a grim geometry; empty output means full screen.
# Non-zero exit means the selection was cancelled.
geom_full() {
  :
}

geom_area() {
  slurp
}

geom_active() {
  hyprctl activewindow -j | jq -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"'
}

geom_picker() {
  local ws=$(hyprctl monitors -j | jq -c '[.[].activeWorkspace.id]')
  hyprctl clients -j \
    | jq -r --argjson ws "$ws" '.[] | select(.workspace.id as $id | $ws | index($id)) | "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"' \
    | slurp -r
}

# ========================
# Main Execution
# ========================
if [[ $# -eq 0 ]]; then
  mode="save"
  chosen=$(printf '%s\n' "${options[@]}" | rofi -dmenu \
    -theme "$THEME" \
    -theme-str "window {width: 400px;}" \
    -theme-str "listview {columns: 1; lines: 6;}" \
    -theme-str 'textbox-prompt-colon {str: "[SHOT]";}' \
    -p "$prompt")
else
  mode="copy"
  chosen="$1"
fi

case "$chosen" in
  *"[FULL]"*)   geom_fn=geom_full ;;
  *"[AREA]"*)   geom_fn=geom_area ;;
  *"[ACTIVE]"*) geom_fn=geom_active ;;
  *"[PICK]"*)   geom_fn=geom_picker ;;
  *"[5SEC]"*)   countdown 5;  geom_fn=geom_full ;;
  *"[10SEC]"*)  countdown 10; geom_fn=geom_full ;;
  *)            exit 0 ;;
esac

# Let rofi close before capturing
sleep 0.2

geometry=$($geom_fn) || exit 0
grim_args=()
[[ -n "$geometry" ]] && grim_args=(-g "$geometry")

# Handle result
if [[ "$mode" == "save" ]]; then
  mkdir -p "$SCREENSHOT_DIR"
  grim "${grim_args[@]}" "$FULL_PATH" || exit 1
  wl-copy --type image/png < "$FULL_PATH"
  notify "[SHOT] Saved" "Path: ${FULL_PATH/#$HOME/\~}\nCopied to clipboard"
else
  grim "${grim_args[@]}" - | wl-copy --type image/png || exit 1
  notify "[SHOT] Copied" "Copied to clipboard"
fi
