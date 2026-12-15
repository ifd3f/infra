{
  config,
  pkgs,
  lib,
  self,
  nixos-hardware,
  ...
}:
with lib;
{
  imports = [
    nixos-hardware.nixosModules.common-cpu-intel
    nixos-hardware.nixosModules.dell-xps-13-9315

    ./boot.nix
    ./fs.nix
    ./net.nix
  ];

  _class = "nixos";
  nixpkgs.system = "x86_64-linux";
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  networking = {
    hostName = "laptop58998326-757a-4831-9791-44111ac43ae5";
    hostId = "3955d964";
  };

  astral = {
    roles.pc.enable = true;

    sshd.enable = true;
    zfs-utils.enable = true;
    nix-utils.enable = true;
  };

  programs.sway.enable = true;

  powerManagement.cpuFreqGovernor = lib.mkDefault "powersave";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  hardware.enableRedistributableFirmware = lib.mkDefault true;

  time.timeZone = "US/Pacific";

  system.stateVersion = "26.11";

  # TODO: get rid of it when done deving
  nix.settings.require-sigs = false;
}
