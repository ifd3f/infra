{ config, lib, ... }:
with lib;
let
  mkIPOption =
    description:
    mkOption {
      inherit description;
      type = types.str;
    };
in
{
  options = {
    hostConfig.ip = {
      wan4 = mkIPOption "WAN IPv4 assigned by Contabo";
      wan6 = mkIPOption "WAN IPv6 assigned by Contabo";
      wg = mkIPOption "IPv6 of the VPN interface";
    };
  };

  config = {
    hostConfig.ip = {
      wan4 = "154.53.59.80";
      wan6 = "2605:a141:2108:6306::1";
      wg = "fd33:db02:4c5f:f00::1";
    };

    networking.useDHCP = false;
    networking.useNetworkd = false;

    systemd.network.enable = true;

    systemd.network.networks.ens18 = {
      matchConfig.Name = "ens18";

      address = [
        "${config.hostConfig.ip.wan4}/21"
        "${config.hostConfig.ip.wan6}/64"
      ];

      gateway = [
        "154.53.56.1"
        "fe80::1"
      ];

      domains = [
        "1.0.0.1"
        "1.1.1.1"
        "2606:4700:4700::1001"
        "2606:4700:4700::1111"
      ];
    };

    systemd.network.networks.wgwan = {
      matchConfig.Name = "wgwan";

      address = [
        "${config.hostConfig.ip.wg}/64"
      ];
    };

    systemd.network.netdevs.wgwan = {
      netdevConfig = {
        Name = "wgwan";
        Kind = "wireguard";
      };

      wireguardConfig = {
        # JQOVZw+I/wWV3v1s2pjMoZVQowa5IM/tL6xns3MhwTM=
        PrivateKeyFile = "/run/systemd/netif/wg.key";
        ListenPort = 51280;
      };

      wireguardPeers = [
        {
          PublicKey = "T9d1eHhKunjjDvloQcngrNPleo/8NgOUUAhGGnsXnHI=";
          AllowedIPs = "fd33:db02:4c5f:f00::c:1/128";
        }
      ];
    };

    systemd.services.provision-wgwan-key = {
      wantedBy = [ "systemd-networkd.service" ];
      before = [ "systemd-networkd.service" ];

      script = ''
        touch /run/systemd/netif/wg.key
        chown root:systemd-network /run/systemd/netif/wg.key
        chmod 660 /run/systemd/netif/wg.key
        cat /boot/wg.key > /run/systemd/netif/wg.key
      '';
    };

    networking.firewall.allowedUDPPorts = [ 51280 ];
  };
}
