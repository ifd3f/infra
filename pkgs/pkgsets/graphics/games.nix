{
  description = "Games";

  selector =
    ps:
    with ps;
    lib.optionals ps.stdenv.hostPlatform.isLinux [
      dolphin-emu
      gamescope
      lutris
      openttd-jgrpp
      pcsx2
      prismlauncher
      rpcs3
      steam
    ];

  nixos = {
    programs.steam = {
      enable = true;
      # localNetworkGameTransfers.openFirewall = true;
    };
  };
}
