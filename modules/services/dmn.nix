{inputs, ...}: {
  flake.nixosModules.dmn = {config, ...}: {
    imports = [inputs.dmn.nixosModules.default];

    sauce.secrets."dmn/env" = {
      restartUnits = ["dmn.service"];
    };

    v3x.backup.paths = ["/var/lib/private/dmn"];

    services.dmn = {
      enable = true;
      host = config.v3x.address;
      port = 3200;
      environmentFile = config.sauce.secrets."dmn/env".path;
    };

    systemd.services.dmn = {
      after = ["wireguard-wg0.service"];
      wants = ["wireguard-wg0.service"];
      unitConfig.RequiresMountsFor = ["/var/lib/private/dmn"];
    };
  };
}
