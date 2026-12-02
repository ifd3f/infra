{ config, ... }:
{
  systemd.network.networks.wgwan = {
    name = "wgwan";

    networkConfig = {
      Description = "Uplink to rest of the everything";
      Address = "${config.vpnIP}/64";
    };
  };

  systemd.network.netdevs.wgwan = {
    netdevConfig = {
      Name = "wgwan";
      Description = "Uplink to rest of the everything";
      Kind = "wireguard";
    };

    wireguardConfig = {
      PrivateKeyFile = "/boot/wg.key";
      ListenPort = 51820;
    };

    wireguardPeers = [
      {
        # admin
        AllowedIPs = "fd33:db02:4c5f:0f00::c:1/128";
        PublicKey = "T9d1eHhKunjjDvloQcngrNPleo/8NgOUUAhGGnsXnHI=";
      }
    ];
  };

  networking.firewall.allowedUDPPorts = [
    config.systemd.network.netdevs.wgwan.wireguardConfig.ListenPort
  ];
}
