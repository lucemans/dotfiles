_: {
  flake.nixosModules.uxplay = {
    lib,
    pkgs,
    ...
  }: {
    environment.systemPackages = [
      (pkgs.writeShellScriptBin "uxplay-fighter" ''
        exec ${lib.getExe pkgs.uxplay} -n fighter -nh -pw -p -vs waylandsink -avdec "$@"
      '')
    ];

    services.avahi = {
      enable = true;
      publish = {
        enable = true;
        userServices = true;
      };
    };

    networking.firewall = {
      allowedTCPPorts = [7000 7001 7100];
      allowedUDPPorts = [6000 6001 7011];
    };
  };
}
