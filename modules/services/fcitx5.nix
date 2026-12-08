{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  cfg = config.my.services.fcitx5;
  inherit (config.my.constants) username;
  kanaemi = inputs.kanaemi.packages.${pkgs.stdenv.hostPlatform.system}.kanaemi;
in
{
  options.my.services.fcitx5 = {
    enable = lib.mkEnableOption "fcitx5";
    kanaemi.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
    };
  };

  config = lib.mkIf cfg.enable {
    nix.settings = lib.mkIf cfg.kanaemi.enable {
      substituters = [ "https://kanaemi.cachix.org" ];
      trusted-substituters = [ "https://kanaemi.cachix.org" ];
      trusted-public-keys = [ "kanaemi.cachix.org-1:TIkDbHQ6HmPzHQBXdOVhLSTff2LiCWJOJhKdIUWC238=" ];
    };

    home-manager.users.${username} = {
      i18n.inputMethod = {
        enable = true;
        type = "fcitx5";
        fcitx5 =
          let
            base = {
              waylandFrontend = true;
              settings = {
                globalOptions = {
                  Hotkey = {
                    "TriggerKeys/0" = "Super+space";
                    AltTriggerKeys = "";
                  };
                };
                inputMethod = {
                  GroupOrder."0" = "Default";
                  "Groups/0" = {
                    Name = "Default";
                    "Default Layout" = "us";
                  };
                  "Groups/0/Items/0".Name = "keyboard-us";
                };
              };
            };

            kanaemiSettings = {
              addons = [ kanaemi ];
              settings.inputMethod = {
                "Groups/0".DefaultIM = "kanaemi";
                "Groups/0/Items/1".Name = "kanaemi";
              };
            };
          in
          lib.recursiveUpdate base (if cfg.kanaemi.enable then kanaemiSettings else { });
      };
    };
  };
}
