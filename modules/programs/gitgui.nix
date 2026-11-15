{inputs, ...}: {
  flake.nixosModules.gitgui = {pkgs, ...}: {
    environment.systemPackages = [inputs.gitgui.packages.${pkgs.stdenv.hostPlatform.system}.default];
  };
}
