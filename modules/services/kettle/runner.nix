{inputs, ...}: let
  inherit (import ./topology.nix) code forge;
  inherit (import ../../network/services.nix) services;
in {
  flake.nixosModules.kettleRunner = {
    config,
    lib,
    pkgs,
    ...
  }: let
    inherit (pkgs.stdenv.hostPlatform) system;
    inherit (config.sops) secrets;
    inherit (config.sauce) templates;

    onHost = service: config.networking.hostName == service.host;
    codeUrl =
      if onHost code
      then "ws://127.0.0.1:${toString code.port}"
      else "wss://${services.code.name}";
    forgeUrl =
      if onHost forge
      then "http://127.0.0.1:${toString forge.port}"
      else "https://${services.forge.name}";

    agentConfigs = import ../../agent/configs;
    preferences = import ../../agent/configs/model-preferences.nix;

    omp = import ./omp.nix {
      inherit inputs lib pkgs;
      inferenceToken = templates.kettle_runner_inference_token.path;
    };

    agents =
      lib.mapAttrsToList (path: file: pkgs.writeText (baseNameOf path) file.text)
      ((import ../../agent/configs/general/subagents).files "omp" "agents")
      ++ omp.reviewers;

    k5f = inputs.kettle-forge.packages.${system}.k5f;
    planEnv = inputs.plan-env-md.packages.${system}.plan-env-md-mcp;
    planEnvCommand = lib.getExe' planEnv "plan-env-md-mcp";

    envFiles = [templates.kettle_runner_agent_env.path];
    extraPath = [planEnv];

    extraPathWithPython = extraPath ++ [pkgs.python3];
    planEnvConfig.".config/plan-env-md/config" = secrets.kettle_plan_env_config.path;

    kettleOmp =
      (import "${inputs.kettle-code}/nix/harnesses" {
        inherit pkgs;
        omp = null;
        codex = null;
        opencode = null;
      }).omp;
    ompNetworkDeny = kettleOmp.networkDeny;
  in {
    sops.secrets = {
      kettle_runner_key.mode = "0400";
      kettle_runner_launcher_token.mode = "0400";
      kettle_plan_env_config.mode = "0400";
    };

    sauce.secrets = {
      "v3x/agent-token" = {};
      "v3x/inference-token" = {};
    };

    sauce.templates = {
      kettle_runner_agent_env = {
        mode = "0400";
        content = ''
          ANTHROPIC_AUTH_TOKEN="${config.sauce.placeholder."v3x/agent-token"}"
          ANTHROPIC_API_KEY="${config.sauce.placeholder."v3x/agent-token"}"
        '';
      };
      kettle_runner_antigravity_env = {
        mode = "0400";
        content = ''
          GEMINI_API_KEY="${config.sauce.placeholder."v3x/agent-token"}"
        '';
      };
      kettle_runner_inference_token = {
        owner = "kettle-runner";
        mode = "0400";
        content = config.sauce.placeholder."v3x/inference-token";
      };
    };

    services.kettle-runner = {
      enable = true;
      machine = lib.removePrefix "v3x-" config.networking.hostName;
      codeUrl = "${codeUrl}/api/v1/runners/connect";
      keyFile = secrets.kettle_runner_key.path;
      forge = {
        package = k5f;
        url = forgeUrl;
        launcherTokenFile = secrets.kettle_runner_launcher_token.path;
      };
      network.defaultMode = "internet";

      network.allow = map (svc: "${svc.name}:443") [services.inference services.agent services.search];
      devices.kvm.repos = ["open-lavatory/ecosystem"];
      devices.gpus =
        {
          v3x-mediabus = {
            "0000:01:00.0" = {
              renderNode = "/dev/dri/renderD129";
              driver = "nvidia";
              deviceNode = "/dev/nvidia0";
            };
            "0000:05:00.0" = {
              renderNode = "/dev/dri/renderD128";
              driver = "nvidia";
              deviceNode = "/dev/nvidia1";
            };
          };
          # v3x-fighter."0000:01:00.0" = {
          #   renderNode = "/dev/dri/renderD129";
          #   driver = "nvidia";
          #   deviceNode = "/dev/nvidia0";
          # };
        }.${
          config.networking.hostName
        } or {
        };
      kinds = {
        all.skills = lib.attrValues (agentConfigs.skillsOf pkgs agentConfigs.targets.kettle.all);
        all.systemPrompt = agentConfigs.promptOf pkgs agentConfigs.targets.kettle.all;
        coordinator.skills = lib.attrValues (agentConfigs.skillsOf pkgs agentConfigs.targets.kettle.coordinator);
        coordinator.systemPrompt = agentConfigs.promptOf pkgs agentConfigs.targets.kettle.coordinator;
        triage.systemPrompt = agentConfigs.promptOf pkgs agentConfigs.targets.kettle.triage;
      };

      harnesses.omp = {
        enable = true;
        inherit agents;
        settings = {
          modelRoles = {
            default = "${preferences.openai_luna}:high";
            tiny = preferences.openai_luna;
            smol = preferences.anthropic_haiku;
            task = preferences.anthropic_sonnet;
          };
          providers.maxInFlightRequests = {
            anthropic = 3;
            openai = 3;
            moonshot = 3;
            meta = 3;
          };
          advisor.enabled = false;
          symbolPreset = "nerd";
          retry.fallbackChains.web = ["web/hosted" "web/searxng"];
          searxng.endpoint = "https://${services.search.name}";
          secrets.enabled = true;
          title.generator = "tiny";

          setupVersion = 2;
          dev.autoqaConsent = "denied";
        };
        mcpServers.plan_env = {
          type = "stdio";
          command = planEnvCommand;
        };
        files =
          {
            ".omp/agent/models.yml" = "${omp.models}";
          }
          // planEnvConfig;
        inherit envFiles extraPath;
        secretFiles = [templates.kettle_runner_inference_token.path];
      };

      harnesses.codex = {
        enable = true;
        package = pkgs.fetchzip {
          name = "codex-0.169.1";
          url = "https://github.com/openai/codex/releases/download/rust-v0.169.1/codex-package-x86_64-unknown-linux-musl.tar.gz";
          hash = "sha256-6xSezMtktwmBLbMmQAAxcg6Z2BZaKGV+/DouGIkmux4=";
          stripRoot = false;
          meta.mainProgram = "codex";
          meta.platforms = ["x86_64-linux"];
        };
        inherit envFiles;
        extraPath = extraPathWithPython;
        extraDeny = ompNetworkDeny;
        settings = {
          model_provider = "v3x";
          model = "gpt-6.2-sol";
          model_providers.v3x = {
            name = "v3x agent gateway";
            base_url = "https://${services.agent.name}/v1";
            env_key = "ANTHROPIC_API_KEY";
            wire_api = "responses";
          };
          mcp_servers = {
            plan_env.command = planEnvCommand;
          };
        };
        files = planEnvConfig;
      };
      harnesses.opencode = {
        enable = true;
        inherit envFiles;
        extraPath = extraPathWithPython;
        extraDeny = ompNetworkDeny;
        settings = {
          share = "disabled";
          autoupdate = false;
          disabled_providers = ["anthropic"];
          provider.openai.options = {
            baseURL = "https://${services.agent.name}/v1";
            apiKey = "{env:ANTHROPIC_API_KEY}";
          };
          mcp = {
            plan_env = {
              type = "local";
              command = [planEnvCommand];
            };
          };
        };
        files = planEnvConfig;
      };

      harnesses.muse = {
        enable = true;
        inherit envFiles;
        extraPath = extraPathWithPython;
        models = ["muse-wonder-1.0" "muse-wonder-1.0-contributor" "muse-wonder-full-1.0" "muse-wonder-full-1.0-contributor" "muse-spark-1.3"];
        extraDeny = ompNetworkDeny;
        env.MUSE_API_KEY_ENV = "ANTHROPIC_API_KEY";
        settings.endpoint_transport.base_url = "https://${services.agent.name}/v1";
        mcpServers.plan_env.command = planEnvCommand;
        files = planEnvConfig;
      };

      harnesses.claude = {
        enable = true;
        inherit (inputs.kettle-code.legacyPackages.${system}.harnesses.claude) package;
        inherit envFiles;
        extraPath = extraPathWithPython;
        extraDeny = ompNetworkDeny;
        env = {
          ANTHROPIC_BASE_URL = "https://${services.agent.name}";
          CLAUDE_CODE_ENABLE_GATEWAY_MODEL_DISCOVERY = "1";
          ANTHROPIC_DEFAULT_OPUS_MODEL = "claude-opus-5-5";
          ANTHROPIC_DEFAULT_SONNET_MODEL = "claude-sonnet-5-5";
          ANTHROPIC_DEFAULT_HAIKU_MODEL = "claude-haiku-5-5";
        };
        settings = {
          permissions.defaultMode = "bypassPermissions";
          feedbackDrafts = "off";
        };
        files = planEnvConfig;
      };

      harnesses.antigravity = {
        enable = true;
        envFiles = [templates.kettle_runner_antigravity_env.path];
        extraPath = extraPathWithPython;
        env.GOOGLE_GEMINI_BASE_URL = "https://${services.agent.name}";
        settingsFile = ".gemini/antigravity-cli/settings.json";
        settings.modelProvider = "gemini";
      };
    };
  };
}
