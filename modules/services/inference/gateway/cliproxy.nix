_: {
  flake.nixosModules.cliproxy = {config, ...}: let
    port = 8317;
    stateDir = "/var/lib/cli-proxy-api";
  in {
    sops = {
      secrets = {
        watch_cliproxy_api_key.mode = "0400";
        watch_cliproxy_management_password.mode = "0400";
      };

      templates.watch_cliproxy_env = {
        mode = "0400";
        content = ''
          MANAGEMENT_PASSWORD=${config.sops.placeholder.watch_cliproxy_management_password}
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
            - "${config.sops.placeholder.watch_cliproxy_api_key}"

          remote-management:
            allow-remote: true
            secret-key: ""

          quota-exceeded:
            switch-project: true

          oauth-excluded-models:
            antigravity:
              - "claude-*"
              - "gpt-*"
              - "gemini-3*"
              - "gemini-4-argon-high"
              - "gemini-4-carbon-high"
              - "gemini-4-hydrogen-xhigh"

          antigravity:
            sensitive-words-replace:
              "RFC 2119 keywords: MUST, REQUIRED, SHOULD, RECOMMENDED, MAY, OPTIONAL. `NEVER` = `MUST NOT`; `AVOID` = `SHOULD NOT`.": ""
              "Read xd://<tool> for full docs + JSON schema before first use.": ""
              "You are omp's trusted coding assistant.": "You are a trusted coding assistant."
              "Touch displayed changed lines only; `…`, `..`, collapsed `N-M:` and out-of-window lines UNSEEN.": "Edit only lines that the read output showed."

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
        image = "eceasy/cli-proxy-api:v8.0.77";

        extraOptions = ["--network=host"];

        environmentFiles = [config.sops.templates.watch_cliproxy_env.path];

        environment = {
          TZ = config.time.timeZone;
          MANAGEMENT_STATIC_PATH = "/data/static";
        };

        volumes = [
          "${config.sops.templates.watch_cliproxy_config.path}:/CLIProxyAPI/config.yaml:ro"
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
