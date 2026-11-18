{
  flake.nixosModules.discord = {
    config,
    inputs,
    lib,
    pkgs,
    ...
  }: let
    discordPkgs = import inputs.nixpkgs-discord {
      inherit (pkgs.stdenv.hostPlatform) system;
      config.allowUnfree = true;
    };
  in {
    users.users.luc.packages = [
      (discordPkgs.discord.override {
        withVencord = true;
        # Chromium keeps only the last --enable-features, so the wrapper's WaylandWindowDecorations is repeated here.
        commandLineArgs = "--enable-features=WaylandWindowDecorations,VaapiOnNvidiaGPUs";
      })
    ];

    # nvidia-vaapi-driver 0.0.18 is the first release that decodes in Chromium, and the system nixpkgs pin ships 0.0.17.
    hardware = lib.mkIf (lib.elem "nvidia" config.services.xserver.videoDrivers) {
      nvidia.videoAcceleration = false;
      graphics.extraPackages = [discordPkgs.nvidia-vaapi-driver];
    };
  };
}
