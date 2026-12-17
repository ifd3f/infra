{
  boot.initrd.luks.devices.cryptroot.device = "/dev/disk/by-uuid/0557f219-e5d6-41e4-9a90-fa0f1bf6318e";

  fileSystems."/" = {
    device = "main";
    fsType = "tmpfs";
    options = [ "size=64M" ];
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/4767-7B5A";
    fsType = "vfat";
    options = [
      "fmask=0022"
      "dmask=0022"
    ];
  };

  fileSystems."/nix" = {
    device = "/dev/mapper/deesk-nix";
    fsType = "ext4";
  };

  fileSystems."/var" = {
    device = "/dev/mapper/deesk-var";
    fsType = "ext4";
  };

  fileSystems."/home" = {
    device = "/dev/mapper/deesk-home";
    fsType = "xfs";
  };

  fileSystems."/etc" = {
    device = "/dev/mapper/deesk-etc";
    fsType = "ext4";
  };

  fileSystems."/opt/games" = {
    device = "/dev/mapper/deesk-games";
    fsType = "xfs";
  };

  fileSystems."/tmp" = {
    device = "/dev/mapper/deesk-tmp";
    fsType = "ext4";
  };

  swapDevices = [
    { device = "/dev/mapper/deesk-swap"; }
  ];
}
