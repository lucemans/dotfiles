{
  self,
  inputs,
  ...
}: {
  imports = [
    ./configuration.nix
    ./disko.nix
    ./hardware.nix
  ];

  flake.nixosConfigurations = {
    v3x-teapot = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = {inherit inputs self;};
      modules = [
        inputs.sops-nix.nixosModules.sops
        inputs.secret-sauce.nixosModules.default
        inputs.disko.nixosModules.disko
        self.nixosModules.teapot
        self.nixosModules.teapotDisko
        self.nixosModules.teapotPhysical
      ];
    };
  };
}
