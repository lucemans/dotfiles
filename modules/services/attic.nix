{inputs, ...}: {
  flake.nixosModules.attic = {config, ...}: {
    imports = [
      inputs.attic.nixosModules.atticd
    ];

    sauce.secrets."attic/server-token" = {
      maxLength = 16384;
      note = "The RS256 private key of atticd, base64 encoded.";
      mode = "0400";
    };

    sauce.templates.atticd_env = {
      mode = "0400";
      content = ''
        ATTIC_SERVER_TOKEN_RS256_SECRET_BASE64=${config.sauce.placeholder."attic/server-token"}
      '';
    };

    services.atticd = {
      enable = true;

      environmentFile = config.sauce.templates.atticd_env.path;

      settings = {
        listen = "${config.v3x.address}:8082";
        api-endpoint = "https://cache.v3x.host";
        jwt = {};
        garbage-collection = {
          interval = "12 hours";
          default-retention-period = "3 months";
        };
        chunking = {
          nar-size-threshold = 64 * 1024;

          min-size = 16 * 1024;

          avg-size = 64 * 1024;

          max-size = 256 * 1024;
        };
      };
    };

    systemd.services.atticd = {
      after = ["wireguard-wg0.service"];
      wants = ["wireguard-wg0.service"];
    };
  };
}
