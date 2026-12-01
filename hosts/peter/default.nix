{
  self,
  inputs,
  ...
}: {
  imports = [
    ./configuration.nix
    ./hardware.nix
  ];

  flake.nixosConfigurations = {
    v3x-peter = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = {inherit inputs self;};
      modules = [
        self.nixosModules.peter
        self.nixosModules.peterPhysical
      ];
    };
  };
}
