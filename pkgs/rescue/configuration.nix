{
  lib,
  pkgs,
  modulesPath,
  ...
}:
with lib;
{
  _class = "nixos";

  imports = [
    "${modulesPath}/installer/cd-dvd/installation-cd-minimal.nix"
    "${modulesPath}/installer/cd-dvd/channel.nix"
  ];

  networking.networkmanager.enable = true;
  networking.hostName = "rescuedisk";
  networking.hostId = "8290ce11";

  users.mutableUsers = false;

  astral = {
    roles.common.enable = true;
    zfs-utils.enable = true;
    pkgsets = {
      basics.enable = true;
      cli-env.enable = true;
      utils.enable = true;
    };
  };

  services.tailscale.enable = true;

  # extra packages
  environment.systemPackages = with pkgs; [
    fio
  ];
}
