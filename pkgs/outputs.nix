{
  self,
  inputs,
  config,
  ...
}:
{
  _class = "flake";

  perSystem =
    {
      self',
      system,
      pkgs,
      ...
    }:
    {
      packages = {
        inherit (pkgs.astral)
          astrid-de
          astrid-home
          myorilla
          nvim-pack
          ;

        rescue =
          (config.astral.nixosSystem {
            specialArgs.self = self;

            # these provide modules that are enabled upon import so they go in specialArgs
            specialArgs.nixos-hardware = config.astral.nixos-hardware;
            specialArgs.microvm = config.astral.microvm;

            modules = [
              {
                nixpkgs.overlays = [ self.overlays.default ];
                nixpkgs.hostPlatform = system;
              }

              # this must be enabled with services.flatpak.enable, so fine to add in here
              inputs.nix-flatpak.nixosModules.nix-flatpak

              self.nixosModules.default
              ./rescue/configuration.nix
            ];
          }).config.system.build.isoImage;
      };
    };
}
