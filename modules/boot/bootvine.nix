{
  config,
  lib,
  ...
}:
let
  cfg = config.my.boot.bootvine;
in
{
  options.my.boot.bootvine.enable = lib.mkEnableOption "bootvine";

  config = lib.mkIf cfg.enable {
    services.bootvine = {
      enable = true;
      # nvidia is loaded in stage 2, which blanks kmscon in the middle of the boot
      kmscon.enable = lib.mkIf config.my.hardware.gpu.nvidia.enable false;
    };
  };
}
