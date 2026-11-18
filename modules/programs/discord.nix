{
  flake.nixosModules.discord = {
    config,
    inputs,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.programs.discord;
    discordPkgs = import inputs.nixpkgs-discord {
      inherit (pkgs.stdenv.hostPlatform) system;
      config.allowUnfree = true;
    };
  in {
    options.programs.discord.nvidiaRenderNode = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "/dev/dri/by-path/pci-0000:01:00.0-render";
      description = "Render node of the NVIDIA GPU that decodes Discord video. Use a by-path name, since render node numbers change between boots.";
    };

    config = {
      users.users.luc.packages = [
        (discordPkgs.discord.override {
          withVencord = true;
          # Discord's Sentry code replaces --enable-features, so VaapiOnNvidiaGPUs cannot reach the GPU process. This switch forces the node past the NVIDIA skip.
          commandLineArgs = lib.optionalString (cfg.nvidiaRenderNode != null) "--hardware-video-device-path=${cfg.nvidiaRenderNode}";
        })
      ];

      # nvidia-vaapi-driver 0.0.18 is the first release that decodes in Chromium, and the system nixpkgs pin ships 0.0.17.
      hardware = lib.mkIf (lib.elem "nvidia" config.services.xserver.videoDrivers) {
        nvidia.videoAcceleration = false;
        graphics.extraPackages = [discordPkgs.nvidia-vaapi-driver];
      };
    };
  };
}
