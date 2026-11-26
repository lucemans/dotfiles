_: let
  inherit (import ./topology.nix) code machines;
  inherit (import ../../network/hosts.nix) hosts;
  inherit (import ../../network/services.nix) services;
in {
  flake.nixosModules.kettleCode = {config, ...}: {
    assertions = [
      {
        assertion = config.networking.hostName == code.host;
        message = "kettleCode is imported on ${config.networking.hostName}, but modules/services/kettle/topology.nix names ${code.host} as k5c's host.";
      }
    ];

    sauce.secrets."v3x/inference-token" = {};

    services.kettle-code = {
      enable = true;
      bind = "0.0.0.0:${toString code.port}";
      publicUrl = "https://${services.code.name}";
      inherit machines;

      editorSsh = {
        listen = "0.0.0.0:${toString code.editorSshPort}";
        publicAddress = "${hosts.${code.host}.address}:${toString code.editorSshPort}";
        openFirewall = false;
      };

      runUnsettledBuildOutputDays = 14;
      runPowerDownSecs = 15;
      runArchiveDays = 7;
      runRetentionDays = -1;

      modelRoutes = [
        {
          prefix = "v3x-inference/openrouter/";
          label = "OpenRouter";
          mark = "openrouter";
        }
      ];

      prices.sources = ["manual" "harness" "metered_usage" "litellm_proxy" "litellm_public" "openrouter"];

      chatTitles = {
        generator = "endpoint";
        endpoint = {
          baseUrl = "https://${services.inference.name}/v1";
          model = "v3x-m/titlegen";
          apiKeyFile = config.sauce.secrets."v3x/inference-token".path;
        };
        maxTokens = 32;
      };

      turnSummaries = {
        endpoint = {
          baseUrl = "https://${services.inference.name}/v1";
          model = "v3x-m/summarizer";
          apiKeyFile = config.sauce.secrets."v3x/inference-token".path;
        };
        thinkingOff = true;
        maxTokens = 3072;
      };

      integrations.litellm = {
        url = "https://${services.inference.name}";
        keyFile = config.sauce.secrets."v3x/inference-token".path;
      };

      pasteScan.enable = true;
    };
  };
}
