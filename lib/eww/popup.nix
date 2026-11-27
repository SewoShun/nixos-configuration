# Script behind the popup keys: toggles an eww popup window. Built here so that
# the eww module can hand it to niri as an action.
{
  pkgs,
  eww,
  niri,
}:
pkgs.writeShellApplication {
  name = "eww-popup";
  runtimeInputs = with pkgs; [
    eww
    gnugrep
    jq
    niri
  ];
  text =
    builtins.readFile ../../config/eww-scripts/focused-output.sh
    + builtins.readFile ../../config/eww-scripts/popup.sh;
}
