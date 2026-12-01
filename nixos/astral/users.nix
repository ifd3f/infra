# Preconfigured users common to multiple machines.
{ config, ... }:
let
  sshKeyDatabase = config.astral.lib.sshKeyDatabase;

  # Helper to create a user with the given name and presets.
  # This is so that we can have consistently-configured users across
  # all machines, enabled with a simple `astral.users.<user>.enable = true`.
  mkUserModule =
    name:
    {
      description,
      isAutomationUser,
      sshKeys ? [ ],
      enableByDefault ? false,
      defaultGroups ? [ ],
    }:
    {
      pkgs,
      lib,
      config,
      ...
    }:
    with lib;
    {
      options.astral.users."${name}" = {
        enable = mkOption {
          description = "Enable ${if isAutomationUser then "system" else "normal"} user ${user}";
          default = enableByDefault;
          type = types.bool;
        };

        extraGroups = mkOption {
          description = "Extra groups for ${user}";
          default = [ ];
          type = types.listOf types.str;
        };
      };

      config.users =
        let
          cfg = config.astral.users."${name}";
        in
        mkIf cfg.enable {
          groups.${name} = { };
          users."${name}" = {
            inherit description;

            openssh.authorizedKeys.keys = sshKeys;
            extraGroups = [
              (if isAutomationUser then "automaton" else "users")
            ]
            ++ defaultGroups
            ++ cfg.extraGroups;

            createHome = !isAutomationUser;
            isNormalUser = !isAutomationUser;
            isSystemUser = isAutomationUser;

            shell = mkIf isAutomationUser pkgs.bashInteractive;

            group = name;
          };
        };
    };

in
{
  _class = "nixos";

  imports = [
    {
      # Pre-create some default groups.
      users.groups.automaton = { };
      users.groups.users = { };
      users.groups.gamers = {
        gid = 420;
      };
    }

    (mkUserModule "astrid" {
      description = "Astrid Yu";
      enableByDefault = true;
      sshKeys = sshKeyDatabase.users.astrid;
      isAutomationUser = false;
      defaultGroups = [
        "dialout"
        "dnsmasq-extra-hosts"
        "docker"
        "gamers"
        "i2c"
        "jackaudio"
        "libvirtd"
        "lpadmin"
        "lxd"
        "netdev"
        "networkmanager"
        "plugdev"
        "systemd-journal" # needed to be able to journalctl
        "vboxsf"
        "vboxusers"
        "wheel"
      ];
    })
    (mkUserModule "alia" {
      description = "Alia Lescoulie";
      sshKeys = sshKeyDatabase.users.alia;
      isAutomationUser = false;
    })

    (mkUserModule "terraform" {
      description = "Terraform Cloud actor";
      sshKeys = sshKeyDatabase.users.terraform;
      isAutomationUser = true;
      defaultGroups = [ "wheel" ];
    })
    (mkUserModule "github" {
      description = "Github Actions actor";
      sshKeys = sshKeyDatabase.users.github;
      isAutomationUser = true;
      defaultGroups = [ "wheel" ];
    })
  ];
}
