{lib, ...}: {
  perSystem = {pkgs, ...}:
    lib.mkIf pkgs.stdenv.hostPlatform.isx86_64 {
      packages.frame-sh-wayland =
        pkgs.runCommand "frame-sh-wayland" {
          nativeBuildInputs = [pkgs.makeWrapper];
          meta = pkgs.framesh.meta;
        } ''
          mkdir -p $out/bin
          makeWrapper ${pkgs.framesh}/bin/framesh $out/bin/framesh \
            --unset NIXOS_OZONE_WL
          ln -s ${pkgs.framesh}/share $out/share
        '';
    };
}
