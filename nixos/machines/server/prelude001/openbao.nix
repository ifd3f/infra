{ config, ... }: {
  services.openbao = {
    # Note that the upstream module sets StateDirectory=openbao and
    # RuntimeDirectory=openbao so we can use /var/lib/openbao

    enable = true;
    settings = {
      ui = false;

      api_addr = "https://${config.networking.fqdn}:8200";
      cluster_addr = "https://${config.networking.fqdn}:8201";

      # Explicitly not providing a seal block in order to
      # use manual shamir seals

      storage.raft = {
        path = "/var/lib/openbao/data";
        node_id = config.networking.hostName;
      };

      telemetry.prometheus = {
        prometheus_retention_time = "24h";
      };

      listener.unix = {
        # BAO_ADDR=unix:///run/openbao/openbao.sock openbao ...
        address = "/run/openbao/openbao.sock";
        socket_mode = "660";
        socket_user = "openbao";
        socket_group = "openbao";
      };

      listener.tcp = {
        address = "[${config.vpnIP}]:8200";
        cluster_address = "[${config.vpnIP}]:8201";
        tls_auto_reload = true;
        tls_cert_file = "/var/lib/openbao/prelude001.crt";
        tls_key_file = "/var/lib/openbao/prelude001.key";
      };
    };
  };

  networking.firewall.allowedTCPPorts = [
    8200
    8201
  ];
}
