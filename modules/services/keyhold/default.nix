{inputs, ...}: {
  flake.nixosModules.keyhold = {...}: {
    imports = [
      inputs.koi.nixosModules.default
    ];

    services.koi = {
      enable = true;
    };
  };
}
