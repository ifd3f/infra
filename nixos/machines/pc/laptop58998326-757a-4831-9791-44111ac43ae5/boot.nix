{ pkgs, ... }:
{
  _class = "nixos";

  boot.loader.efi.canTouchEfiVariables = true;

  boot.loader.grub.enable = false;
  boot.loader.limine = {
    enable = true;
    efiSupport = true;
    biosSupport = false;

    # While the docs say that "it allows gaining root access by passing init=/bin/sh as a kernel parameter,"
    # I have encrypted my drive, so it doesn't actually matter :)
    enableEditor = true;

    style = {
      interface.branding = "meowmeowmeowmeowmeowmmemwmwemewmmweoew";
      wallpaperStyle = "tiled";
    };
  };

  boot.initrd.availableKernelModules = [
    "ahci"
    "nvme"
    "sd_mod"
    "thunderbolt"
    "usb_storage"
    "vmd"
    "xhci_pci"
  ];
  boot.initrd.kernelModules = [ "dm-snapshot" ];
  boot.kernelModules = [ "kvm-intel" ];
  boot.extraModulePackages = [ ];
}
