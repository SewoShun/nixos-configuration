{
  config,
  lib,
  ...
}:
let
  cfg = config.my.services.kmscon;

  # "1e1e2e" -> "30,30,46"
  hexToRgb =
    hex:
    lib.concatMapStringsSep "," (start: toString (lib.fromHexString (lib.substring start 2 hex))) [
      0
      2
      4
    ];

  palette = import ../lib/catppuccin-palette.nix { inherit lib; } {
    palette = config.catppuccin.sources.palette;
    inherit (config.my.catppuccin) flavor;
  };

  # kmscon's names for the 16 terminal colors, in the order of console.colors
  slots = [
    "black"
    "red"
    "green"
    "yellow"
    "blue"
    "magenta"
    "cyan"
    "light-grey"
    "dark-grey"
    "light-red"
    "light-green"
    "light-yellow"
    "light-blue"
    "light-magenta"
    "light-cyan"
    "white"
  ];
in
{
  options.my.services.kmscon.enable = lib.mkEnableOption "kmscon";

  config = lib.mkIf cfg.enable {
    services.kmscon = {
      enable = true;
      config = lib.mkMerge [
        { font-name = "ZedMono Nerd Font Mono"; }
        # catppuccin/nix themes the virtual terminal (console.colors) but not
        # kmscon, so reuse its colors here; bootvine draws with them too
        (lib.mkIf config.my.catppuccin.enable (
          {
            palette = "custom";
            palette-foreground = hexToRgb (lib.removePrefix "#" palette.colors.text);
            palette-background = hexToRgb (lib.removePrefix "#" palette.colors.base);
          }
          // lib.listToAttrs (
            lib.zipListsWith (
              slot: hex: lib.nameValuePair "palette-${slot}" (hexToRgb hex)
            ) slots config.console.colors
          )
        ))
      ];
    };
  };
}
