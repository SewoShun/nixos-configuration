# Prints the name of the focused output, or nothing when niri cannot tell.
# GTK has no primary monitor under niri, so eww windows must name their screen
# explicitly. Concatenated in front of osd.sh and popup.sh (lib/eww/).
focused_output() {
  niri msg --json focused-output | jq -r '.name // empty' || true
}
