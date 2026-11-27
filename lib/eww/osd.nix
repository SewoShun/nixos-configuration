# Script behind the volume and brightness keys: changes the value and drives
# the eww OSD window. Built here so that the eww module can hand it to niri as an action.
{
  pkgs,
  eww,
  niri,
}:
pkgs.writeShellApplication {
  name = "eww-osd";
  runtimeInputs = with pkgs; [
    brightnessctl
    coreutils
    eww
    gawk
    gnugrep
    jq
    niri
    wireplumber
  ];
  text = builtins.concatStringsSep "" (
    map builtins.readFile [
      ../../config/eww-scripts/volume-state.sh
      ../../config/eww-scripts/focused-output.sh
      ../../config/eww-scripts/osd.sh
    ]
  );
}
