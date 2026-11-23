_: let
  inherit (import ../network/services.nix) services;
in {
  flake.nixosModules.freshrss = {
    config,
    lib,
    ...
  }: let
    port = 8090;
    stateDir = "/var/lib/freshrss";
  in {
    sauce = {
      secrets."freshrss/oidc-crypto-key" = {};

      templates.teapot_freshrss_env.content = ''
        OIDC_CLIENT_SECRET=${config.sauce.placeholder."sso/freshrss"}
        OIDC_CLIENT_CRYPTO_KEY=${config.sauce.placeholder."freshrss/oidc-crypto-key"}
      '';
    };

    systemd.tmpfiles.rules = ["d ${stateDir} 0700 root root -"];

    virtualisation.oci-containers = {
      backend = "docker";

      containers.freshrss = {
        image = "freshrss/freshrss:1.29.1";

        extraOptions = [
          "--network=host"
          "--add-host=${services.auth.name}:${config.v3x.address}"
        ];

        environmentFiles = [config.sauce.templates.teapot_freshrss_env.path];

        environment = {
          LISTEN = "${config.v3x.address}:${toString port}";
          TZ = config.time.timeZone;
          CRON_MIN = "*/20";
          BASE_URL = "https://${services.rss.name}";

          OIDC_ENABLED = "1";
          OIDC_PROVIDER_METADATA_URL = "https://${services.auth.name}/oauth2/openid/freshrss/.well-known/openid-configuration";
          OIDC_CLIENT_ID = "freshrss";
          OIDC_SCOPES = "openid profile email";
          OIDC_REMOTE_USER_CLAIM = "preferred_username";
          OIDC_X_FORWARDED_HEADERS = "X-Forwarded-Host X-Forwarded-Proto";

          FRESHRSS_INSTALL = lib.concatStringsSep " " [
            "--auth-type http_auth"
            "--base-url https://${services.rss.name}"
            "--db-type sqlite"
            "--default-user luc"
            "--language en"
          ];
        };

        volumes = ["${stateDir}:/var/www/FreshRSS/data"];
      };
    };

    systemd.services.docker-freshrss = {
      after = ["wireguard-wg0.service"];
      wants = ["wireguard-wg0.service"];
    };
  };
}
