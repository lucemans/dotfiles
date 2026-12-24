{
  self,
  inputs,
  ...
}: {
  imports = [
    ./configuration.nix
  ];

  flake.nixosConfigurations = {
    v3x-missiondos = inputs.nixpkgs.lib.nixosSystem {
      system = "aarch64-linux";
      specialArgs = {inherit inputs self;};
      modules = [
        self.nixosModules.missiondos
      ];
    };
  };
}
