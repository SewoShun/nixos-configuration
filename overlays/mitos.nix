{ config, inputs, ... }:
let
  inherit (config.my.constants) username;
in
{
  nixpkgs.overlays = [ inputs.mitos.overlays.default ];
  home-manager.users.${username}.nixpkgs.overlays = [ inputs.mitos.overlays.default ];
}
