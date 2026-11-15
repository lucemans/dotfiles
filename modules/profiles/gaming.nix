_: {
  flake.nixosModules.gaming = {
    pkgs,
    lib,
    ...
  }: {
    hardware.graphics.enable = lib.mkDefault true;

    programs = {
      gamescope = {
        enable = true;
        capSysNice = true;
        enableWsi = true;
      };

      gamemode.enable = true;

      steam = {
        enable = true;
        extraCompatPackages = with pkgs; [
          proton-ge-bin
        ];
        protontricks.enable = true;
      };
    };

    environment.sessionVariables.__GL_SHADER_DISK_CACHE_SKIP_CLEANUP = "1";

    environment.systemPackages = with pkgs; [
      lutris
      steam-run
      dxvk

      gamescope

      mangohud

      r2modman

      heroic

      bottles

      steamtinkerlaunch

      prismlauncher

      (satisfactorymodmanager.overrideAttrs (old: {
        # WebKitGTK GPU compositing renders SMM black on NVIDIA Wayland sessions.
        preFixup =
          (old.preFixup or "")
          + ''
            gappsWrapperArgs+=(--set WEBKIT_DISABLE_COMPOSITING_MODE 1)
          '';
      }))

      lsfg-vk
      lsfg-vk-ui
    ];
  };
}
