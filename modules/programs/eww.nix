{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.programs.eww;
  inherit (config.my.constants) username;
  homeConfig = config.home-manager.users.${username};

  # names of the windows defined in eww.yuck
  definedWindows = map lib.head (
    lib.filter lib.isList (
      builtins.split "\\(defwindow ([^[:space:]()]+)" (builtins.readFile ../../config/eww/eww.yuck)
    )
  );
  # popup windows in eww.yuck that get a toggle action
  popups = [ "sysmon" ];
in
{
  options.my.programs.eww = {
    enable = lib.mkEnableOption "eww";

    actions = lib.mkOption {
      type = lib.types.raw;
      readOnly = true;
      description = ''
        Commands that drive the OSD and the popups, as argv lists ready for
        niri's `spawn`. Which key runs which action is up to the caller; the
        window names and script arguments stay inside this module.

        - `osd.volume.{up,down,mute}`
        - `osd.brightness.{up,down}`
        - `popup.<name>` toggles that popup on the focused output
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = map (window: {
      assertion = lib.elem window definedWindows;
      message = "eww: window `${window}` is opened by a script but not defined in config/eww/eww.yuck";
    }) ([ "osd" ] ++ popups);

    my.programs.eww.actions =
      let
        eww = homeConfig.programs.eww.package;
        niri = homeConfig.programs.niri.package;
        osd = lib.getExe (import ../../lib/eww/osd.nix { inherit pkgs eww niri; });
        popup = lib.getExe (import ../../lib/eww/popup.nix { inherit pkgs eww niri; });
      in
      {
        osd = {
          volume = lib.genAttrs [ "up" "down" "mute" ] (step: [
            osd
            "volume"
            step
          ]);
          brightness = lib.genAttrs [ "up" "down" ] (step: [
            osd
            "brightness"
            step
          ]);
        };
        popup = lib.genAttrs popups (window: [
          popup
          "toggle"
          window
        ]);
      };

    home-manager.users.${username} =
      let
        palette = import ../../lib/catppuccin-palette.nix { inherit (pkgs) lib; } {
          palette = homeConfig.catppuccin.sources.palette;
          inherit (config.my.catppuccin) flavor;
        };
        workspacesListener = import ../../lib/eww/workspaces.nix {
          inherit pkgs;
          niri = homeConfig.programs.niri.package;
        };
        volumeListener = import ../../lib/eww/volume.nix { inherit pkgs; };
        brightnessListener = import ../../lib/eww/brightness.nix { inherit pkgs; };
        networkListener = import ../../lib/eww/network.nix { inherit pkgs; };
        # the display marked primary, or the first one when none is marked
        primaryMonitor =
          let
            displays = config.my.host.displays;
          in
          lib.findFirst (display: display.primary) (lib.head displays) displays;
        openBars = import ../../lib/eww/bar.nix {
          inherit pkgs;
          eww = homeConfig.programs.eww.package;
        };
      in
      {
        programs.eww = {
          enable = true;
          systemd.enable = true;
        };

        systemd.user.services.eww.Service = {
          # restart the daemon when it is killed or crashes
          Restart = "always";
          RestartSec = 1;
          # windows die with the daemon, so the bars are opened on every start
          # (login, crash, switch) rather than once from niri's startup
          ExecStartPost = lib.getExe openBars;
        };

        # yuck and scss live in the repository as plain files; the files generated
        # from Nix (palette, host differences) are placed next to them
        xdg.configFile = {
          "eww" = {
            source = ../../config/eww;
            recursive = true;
          };
          "eww/colors.scss".text = palette.scss;
          "eww/host.json".text = builtins.toJSON {
            # hosts with a backlight and a battery
            laptop = config.my.hardware.laptop.enable;
            # one bar is opened per monitor
            monitors = map (display: display.name) config.my.host.displays;
            # the system tray is shown only on this monitor's bar
            primaryMonitor = primaryMonitor.name;
          };
          # listeners run scripts from the Nix store, so their paths are generated
          "eww/listeners.yuck".text = ''
            (deflisten workspaces :initial "{}" "${lib.getExe workspacesListener}")
            (deflisten volume :initial "{}" "${lib.getExe volumeListener}")
            (deflisten brightness :initial "0" "${lib.getExe brightnessListener}")
            (deflisten network :initial "{}" "${lib.getExe networkListener}")
          '';
        };
      };
  };
}
