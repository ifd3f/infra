{
  config,
  pkgs,
  lib,
  modulesPath,
  ...
}:
with lib;
{
  _class = "nixos";

  imports = [
    (modulesPath + "/profiles/qemu-guest.nix")

    ./openbao.nix
    ./monitoring.nix
    ./net.nix
  ];

  options.vpnIP = mkOption {
    description = "IPv6 to use for the VPN address";
    type = types.str;
  };

  config = {
    nixpkgs.system = "x86_64-linux";

    vpnIP = "fd33:db02:4c5f:0f00::1:1";

    astral = {
      roles.server.enable = true;

      make-disk-image = {
        enable = true;
        rootGPUID = "59f5cd3c-bdb3-4404-a470-031b05e172e3";
        rootFSUID = "555b89a1-78f8-4adb-a8bc-3a9562ff3a37";
        testSimpleVMGB = 32;
      };
    };

    networking = {
      hostName = "prelude001";
      domain = "bootstrap.infra.astrid.tech";
      hostId = "4007254f";

      hosts = {
        "${config.vpnIP}" = [
          config.networking.fqdn
        ];
      };
    };

    time.timeZone = "US/Pacific";

    services.nginx = {
      enable = true;

      clientMaxBodySize = "16m";
      recommendedTlsSettings = true;
      recommendedOptimisation = true;
      recommendedGzipSettings = true;
    };

    system.stateVersion = "26.11";
  };
}
