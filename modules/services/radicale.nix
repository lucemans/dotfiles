_: {
  flake.nixosModules.radicale = {config, ...}: {
    sauce.secrets = {
      "radicale/luc".note = "The Radicale password of luc, at most 72 bytes.";
      "radicale/htpasswd" = {
        owner = "radicale";
        derive = {
          scheme = "bcrypt";
          htpasswd.luc = "radicale/luc";
        };
      };
    };

    v3x.backup.paths = ["/var/lib/radicale"];

    services.radicale = {
      enable = true;
      settings = {
        server.hosts = ["${config.v3x.address}:5232"];
        auth = {
          type = "htpasswd";
          htpasswd_filename = config.sauce.secrets."radicale/htpasswd".path;
          htpasswd_encryption = "bcrypt";
        };
      };
    };

    systemd.services.radicale = {
      after = ["wireguard-wg0.service"];
      wants = ["wireguard-wg0.service"];
    };
  };
}
