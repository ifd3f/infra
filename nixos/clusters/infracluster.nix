{ lib, ... }:
let
  domain = "base.infra.astrid.tech";

  # allocated out of fd33:db02:4c5f:1001::/64
  # this is for wireguarding and k3s communication
  serverInfo = {
    baseclustsrv1 = {
      vpnIP = "fd33:db02:4c5f:1001::1";
      wgPubKey = "";
    };
    baseclustsrv2 = {
      vpnIP = "fd33:db02:4c5f:1001::2";
      wgPubKey = "";
    };
    baseclustsrv3 = {
      vpnIP = "fd33:db02:4c5f:1001::3";
      wgPubKey = "";
    };
  };

  baseTemplate =
    {
      modulesPath,
      config,
      lib,
      ...
    }:
    let
      qemu-guest = modulesPath + "/profiles/qemu-guest.nix";
    in
    {
      imports = [ "${modulesPath}/profiles/qemu-guest.nix" ];

      networking.domain = domain;
      networking.hosts = lib.mapAttrs' (name: v: {
        name = v.ip;
        value = [ "${name}.${domain}" ];
      }) servers;

      services.openbao = {
        enable = true;
      };

      services.k3s = {
        enable = true;
        nodeName = config.networking.hostName;
        tokenFile = "/boot/k3sToken";
        serverAddr = "https://baseclustsrv1.${domain}:6443";
        images = [
          config.services.k3s.package.airgap-images
        ];
        disable = [ "traefik" ];

        # per node: set nodeIP, nodeExternalIP, serverAddr
      };
    };

  initServer = {
    imports = [ baseTemplate ];
    services.k3s = {
      role = "server";
      clusterInit = true;
    };
  };

  otherServers = {
    imports = [ baseTemplate ];
    services.k3s = {
      role = "server";
    };
  };
in
{
  options.astral.roles.infracluster = {
    enable = lib.mkEnableOption "Cloud infra cluster server";
    role = lib.mkOption {
      description = "Role that this node has";
      type =
        with lib.types;
        enum [
          "server"
          "init-server"
        ];
    };
  };

  config = lib.mkIf cfg.enable {
    services.k3s = lib.mkMerge [
      {
        enable = true;
        nodeName = config.networking.hostName;
        tokenFile = "/boot/k3sToken";
        serverAddr = "https://server1.infraclust.astrid.tech:6443";
        images = [
          config.services.k3s.package.airgap-images
        ];
        disable = [ "traefik" ];

        # per node: set nodeIP, nodeExternalIP, serverAddr
      }
      (lib.mkIf (cfg.role == "server") {
        role = "server";
      })
      (lib.mkIf (cfg.role == "init-server") {
        role = "server";
        clusterInit = true;

        # per node: set nodeIP, nodeExternalIP, serverAddr
      })
    ];

    networking.domain = "infraclust.astrid.tech";
  };
}
