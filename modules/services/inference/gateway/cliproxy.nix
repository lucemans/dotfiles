_: {
  flake.nixosModules.cliproxy = {config, ...}: let
    port = 8317;
    stateDir = "/var/lib/cli-proxy-api";
  in {
    sauce = {
      secrets = let
        key = {
          generator = {
            encoding = "base64url";
            min = 64;
            max = 128;
          };
          mode = "0400";
        };
      in {
        "cliproxy/api-key" = key;
        "cliproxy/management-password" = key;
      };

      templates.watch_cliproxy_env = {
        mode = "0400";
        content = ''
          MANAGEMENT_PASSWORD=${config.sauce.placeholder."cliproxy/management-password"}
        '';
      };

      templates.watch_cliproxy_config = {
        mode = "0400";
        restartUnits = ["docker-cliproxy.service"];
        content = ''
          host: "${config.v3x.address}"
          port: ${toString port}

          auth-dir: "/data/auths"

          api-keys:
            - "${config.sauce.placeholder."cliproxy/api-key"}"

          remote-management:
            allow-remote: true
            secret-key: ""

          quota-exceeded:
            switch-project: true

          models:
            catalog: "https://raw.githubusercontent.com/toppercodes/models/a6d07d972a4906c15bacbd11b13b36cb4dbb9999/models.json"

          oauth-excluded-models:
            antigravity:
              - "claude-*"
              - "gpt-*"

          oauth-model-alias:
            antigravity:
              - name: "gemini-4-argon-high"
                alias: "gemini-4-argon"
                fork: true
              - name: "gemini-4-carbon-high"
                alias: "gemini-4-carbon"
                fork: true
              - name: "gemini-4-hydrogen-xhigh"
                alias: "gemini-4-hydrogen"
                fork: true
              - name: "gemini-4-neon-xhigh"
                alias: "gemini-4-neon"
                fork: true
              - name: "gemini-3.8-flash-high"
                alias: "gemini-3.8-flash"
                fork: true
              - name: "gemini-3.1-flash-lite"
                alias: "gemini-3.1-flash-lite-preview"
                fork: true

          routing:
            strategy: "fill-first"
            session-affinity: true
            session-affinity-subagents: true
            session-affinity-rebind-on: "quota"

          logging-to-file: true
          logs-max-total-size-mb: 1024
          request-log: true

          usage-statistics-enabled: true
          redis-usage-queue-retention-seconds: 3600
        '';
      };
    };

    systemd.tmpfiles.rules = [
      "d ${stateDir} 0700 root root -"
      "d ${stateDir}/auths 0700 root root -"
      "d ${stateDir}/logs 0700 root root -"
      "d ${stateDir}/static 0700 root root -"
    ];

    virtualisation.oci-containers = {
      backend = "docker";

      containers.cliproxy = {
        image = "eceasy/cli-proxy-api:v8.1.35";

        extraOptions = ["--network=host"];

        environmentFiles = [config.sauce.templates.watch_cliproxy_env.path];

        environment = {
          TZ = config.time.timeZone;
          MANAGEMENT_STATIC_PATH = "/data/static";
        };

        volumes = [
          "${config.sauce.templates.watch_cliproxy_config.path}:/CLIProxyAPI/config.yaml:ro"
          "${stateDir}/auths:/data/auths"
          "${stateDir}/logs:/CLIProxyAPI/logs"
          "${stateDir}/static:/data/static"
        ];
      };
    };

    systemd.services.docker-cliproxy = {
      after = ["wireguard-wg0.service"];
      wants = ["wireguard-wg0.service"];
    };
  };
}
