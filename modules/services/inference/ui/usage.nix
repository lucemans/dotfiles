{inputs, ...}: {
  flake.nixosModules.usage = {config, ...}: {
    imports = [inputs.metered-usage.nixosModules.default];

    sauce = {
      secrets = let
        token = {
          generator = {
            encoding = "base64url";
            min = 64;
            max = 128;
          };
          mode = "0400";
        };
      in {
        "metered-usage/token" = token;
        "metered-usage/read-token" = token;
      };

      templates.watch_metered_usage_env = {
        mode = "0400";
        restartUnits = ["metered-usage.service"];
        content = ''
          METERED_USAGE_TOKEN=${config.sauce.placeholder."metered-usage/token"}
          METERED_USAGE_READ_TOKEN=${config.sauce.placeholder."metered-usage/read-token"}
          CLIPROXY_MANAGEMENT_KEY=${config.sauce.placeholder."cliproxy/management-password"}
        '';
      };
    };

    v3x.backup.paths = ["/var/lib/private/metered-usage"];

    services.metered-usage = {
      enable = true;
      host = config.v3x.address;
      port = 3000;
      environmentFile = config.sauce.templates.watch_metered_usage_env.path;
      settings.source = [
        {
          key = "watch";
          name = "watch cliproxy";
          kind = "cliproxy";
          base_url = "http://${config.v3x.address}:8317";
          key_env = "CLIPROXY_MANAGEMENT_KEY";
        }
      ];
    };

    systemd.services.metered-usage = {
      after = ["wireguard-wg0.service" "docker-cliproxy.service"];
      wants = ["wireguard-wg0.service" "docker-cliproxy.service"];
    };
  };
}
