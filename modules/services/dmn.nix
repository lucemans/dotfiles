{inputs, ...}: {
  flake.nixosModules.dmn = {config, ...}: {
    imports = [inputs.dmn.nixosModules.default];

    sops.secrets.dmn_env.restartUnits = ["dmn.service"];

    v3x.backup.paths = ["/var/lib/private/dmn"];

    services.dmn = {
      enable = true;
      host = config.v3x.address;
      port = 3200;
      environmentFile = config.sops.secrets.dmn_env.path;
    };

    systemd.services.dmn = {
      after = ["wireguard-wg0.service"];
      wants = ["wireguard-wg0.service"];
      unitConfig.RequiresMountsFor = ["/var/lib/private/dmn"];
    };
  };
}
