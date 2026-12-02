{ config, ... }: {
  services.prometheus = {
    enable = true;
    # alertmanager.enable = true;
    pushgateway.enable = true;

    exporters = {
      node.enable = true;
    };
  };

  services.grafana = {
    # enable = true;
  };
}
