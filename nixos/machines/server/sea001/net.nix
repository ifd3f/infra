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
      pub4 = mkIPOption "Publicly accessible IPv4";
      pubPrefix6 = mkOption {
        description = "First 8 bytes of IPv6 address, without ::";
        type = types.str;
      };
      intraVIPPrefix6 = mkOption {
        description = "First 8 bytes of intranet IPv6 VIP prefix, without ::";
        type = types.str;
      };
      facadeSuffix6 = mkOption {
        description = "FACADENET IPv6 VIP suffix of this host specifically";
        type = types.str;
      };
    };
  };

  config = {
    hostConfig.ip = {
      pub4 = "154.53.59.80"; # contabo provided
      pubPrefix6 = "2605:a141:2108:6306"; # contabo provided
      intraVIPPrefix6 = "fd33:db02:4c5f:0";
      facadeSuffix6 = "fa:cade:1:1";
    };

    networking.useDHCP = false;
    networking.useNetworkd = false;

    systemd.network.enable = true;

    systemd.network.networks.ens18 = {
      matchConfig.Name = "ens18";

      address = [
        "${config.hostConfig.ip.pub4}/21" # contabo says /21
        "${config.hostConfig.ip.pubPrefix6}::1:1/128" # host itself
        "${config.hostConfig.ip.pubPrefix6}:1337:babe:fa:cade/128" # "anycasted" VPN endpoint. TODO: only allow 51820 on this ip6
      ];

      gateway = [
        "154.53.56.1" # contabo says
        "fe80::1" # contabo says
      ];

      domains = [
        # cloudflare DNS
        "1.0.0.1"
        "1.1.1.1"
        "2606:4700:4700::1001"
        "2606:4700:4700::1111"
      ];
    };

    systemd.network.networks.facadenet = {
      matchConfig.Name = "facadenet";

      networkConfig = {
        IPv4Forwarding = true;
        IPv6Forwarding = true;
        IPMasquerade = "both";
        LinkLocalAddressing = true; # contabo gw is link-local
      };

      address = [
        "${config.hostConfig.ip.intraVIPPrefix6}:${config.hostConfig.ip.facadeSuffix6}/96"
        "${config.hostConfig.ip.intraVIPPrefix6}:fa:cade::1/96"
        "${config.hostConfig.ip.pubPrefix6}:${config.hostConfig.ip.facadeSuffix6}/96"
        "${config.hostConfig.ip.pubPrefix6}:fa:cade::1/96"
      ];
    };

    systemd.network.netdevs.facadenet = {
      netdevConfig = {
        Name = "facadenet";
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
          AllowedIPs = [
            "${config.hostConfig.ip.intraVIPPrefix6}:fa:cade:c:1/128"
            "${config.hostConfig.ip.pubPrefix6}:fa:cade:c:1/128"
          ];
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
