{inputs, ...}: {
  flake.nixosModules.pi = {
    config,
    lib,
    pkgs,
    ...
  }: let
    inherit (import ../../../network/services.nix) services;
  in {
    agentRuntime.harnesses.pi = let
      models = pkgs.writeText "pi-models.json" (builtins.toJSON {
        providers = {
          anthropic = {
            baseUrl = "https://${services.agent.name}";
            models = map (id: {
              inherit id;
              contextWindow = 1050000;
              maxTokens = 128000;
            }) ["gpt-5.6-luna" "gpt-5.6-terra" "gpt-5.6-sol" "gpt-6-astra" "gpt-6.1-sol" "gpt-6.1-terra" "gpt-6.3-astra"];
          };
          "v3x-inference" = {
            baseUrl = "https://${services.inference.name}/v1";
            api = "openai-completions";
            apiKey = "!${pkgs.coreutils}/bin/cat ${lib.escapeShellArg config.sauce.secrets."v3x/inference-token".path}";
            authHeader = true;
            models = map (id: {inherit id;}) [
              "v3x-m/gpt-oss-20b"
              "v3x-m/qwen3.8-27b"
              "v3x-t/qwen3.6-35b-a3b"
            ];
          };
        };
      });
      settings = pkgs.writeText "pi-settings.json" (builtins.toJSON {
        enableInstallTelemetry = false;
        fullscreenCopyOnSelect = true;
        extensions = [
          "${inputs.herdr}/src/integration/assets/pi/herdr-agent-state.ts"
          "${./herdr-metadata.ts}"
        ];
      });
    in {
      command = ["pi"];
      glyph = "π";
      color = "139;233;253";
      blurb = "pi";
      logo = ../../../../assets/icons/pi.png;
      package = pkgs.pi-coding-agent;
      inherit models settings;
    };
  };
}
