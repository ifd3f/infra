{
  fileSystems."/" = {
    device = "root-tmpfs";
    fsType = "tmpfs";
  };

  fileSystems."/nix" = {
    device = "tonmk/nix";
    fsType = "zfs";
  };

  fileSystems."/etc" = {
    device = "tonmk/enc/etc";
    fsType = "zfs";
  };

  fileSystems."/home" = {
    device = "tonmk/enc/home";
    fsType = "zfs";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/9273-1FCA";
    fsType = "vfat";
  };

  fileSystems."/var" = {
    device = "tonmk/enc/var";
    fsType = "zfs";
  };

  swapDevices = [ ];
}
