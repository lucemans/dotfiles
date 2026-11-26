{inputs, ...}: {
  flake.nixosModules.auto-commit = {config, ...}: {
    imports = [
      inputs.auto-commit.nixosModules.default
    ];

    sauce.secrets = {
      "auto-commit/endpoint" = {
        owner = "luc";
        mode = "0400";
      };
      "auto-commit/token" = {
        owner = "luc";
        mode = "0400";
      };
    };

    programs.auto-commit = {
      enable = true;
      endpoint.file = config.sauce.secrets."auto-commit/endpoint".path;
      apiKey.file = config.sauce.secrets."auto-commit/token".path;
      model = "openai/gpt-6-luna";
      settings = {
        context_commits = 10;
        max_tool_calls = 3;
        candidates = 3;
      };
    };
  };
}
