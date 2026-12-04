{
  pkgs,
  config,
  lib,
  ...
}:
with lib;
let
  outerConfig = config;

  nodeSubmodule = types.submodule (
    { name, config, ... }: {
      options = {
        ip.internal = mkOption {
          description = "Internal IPs for communicating with other nodes";
          type = with types; listOf str;
        };
        ip.external = mkOption {
          description = "External IPs for external access";
          type = with types; listOf str;
        };
        role = mkOption {
          description = "Node role";
          type = types.enum [
            "server"
            "agent"
          ];
        };
        clusterInit = mkOption {
          description = "Whether to run --cluster-init on this server. Only valid if this is a server.";
          type = types.bool;
          default = false;
        };
        labels = mkOption {
          description = "Node labels";
          type = with types; listOf str;
          default = [ ];
        };
        taints = mkOption {
          description = "Node taints";
          type = with types; listOf str;
          default = [ ];
        };

        extraNixosModule = {
          description = "Extra NixOS module to add to this node";
          type = types.any;
          default = { };
        };
        nixosModule = {
          description = "Resulting NixOS module of this node";
          type = types.any;
        };
      };

      config = {
        nixosModule = {
          imports = [
            outerConfig.extraNixosModule
            config.extraNixosModule
          ];

          services.k3s =
            if config.role == "server" then
              {
                enable = true;
                nodeIP = config.ip.internal;
                nodeExternalIP = config.ip.external;
              }
            else if config.role == "agent" then
              { enable = true; }
            else
              throw "invalid node.config.role";
        };
      };
    }
  );
in
{
  options = {
    cluster = {
      join.url = mkOption {
        description = "URL used to join nodes to the cluster";
        type = types.str;
      };
      join.tokenFile = mkOption {
        description = "File to get the join token out of";
        type = types.path;
      };

      domain = mkOption {
        description = "Shared networking.domain for all nodes in the cluster";
        type = types.str;
      };
      dns = mkOption {
        description = "Cluster internal DNS server IP (must be in service CIDR range)";
        type = types.str;
      };
      podsCIDR = mkOption {
        description = "CIDR for pods in the cluster";
        type = types.str;
      };
      serviceCIDR = mkOption {
        description = "CIDR for services in the cluster";
        type = types.str;
      };
    };

    nodes = mkOption {
      description = "All the nodes";
      type = with types; attrsOf nodeSubmodule;
    };

    extraNixosModule = {
      description = "Extra NixOS module to add to all nodes";
      type = types.any;
      default = { };
    };
  };

  config = {
  };
}
