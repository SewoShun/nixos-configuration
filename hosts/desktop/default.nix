{ pkgs, ... }:
{
  networking.hostName = "desktop";

  my = {
    host.displays = [
      {
        name = "HDMI-A-1";
        refreshRate = 60;
        width = 1920;
        height = 1080;
        x = 3440;
        y = 0;
      }
      {
        name = "DP-1";
        # primary monitor (CONTEXT.md)
        primary = true;
        refreshRate = 60;
        width = 3440;
        height = 1440;
        x = 0;
        y = 0;
      }
    ];

    catppuccin = {
      enable = true;
      flavor = "mocha";
    };

    hardware = {
      cpu.intel.enable = true;
      gpu.nvidia.enable = true;
      ssd.enable = true;
      bluetooth.enable = true;
    };

    swap.enable = true;

    boot = {
      zswap.enable = true;
      bootvine.enable = true;
      limine.enable = true;
    };

    xdg-portal.enable = true;

    features = {
      nix-enhancement.enable = true;
      cli.enable = true;
      gui.enable = true;
    };

    services = {
      flatpak.enable = true;
      # nordvpn.enable = true;
      openssh.enable = true;
      pipewire.enable = true;
      xremap.enable = true;
    };
  };

  boot.kernelPackages = pkgs.linuxKernel.packages.linux_xanmod_latest;
}
