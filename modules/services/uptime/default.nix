_: {
  flake.nixosModules.missionUptime = {
    imports = [
      ./gatus.nix
      ./prometheus.nix
      ./snmp.nix
    ];
  };
}
