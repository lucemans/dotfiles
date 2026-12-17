{
  flake.nixosModules.llamaModelFetch = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.llamaModels;
    dir = "/var/lib/llama-models";
  in {
    options.llamaModels = {
      files = lib.mkOption {
        type = lib.types.listOf lib.types.attrs;
      };
    };

    config = {
      sauce.secrets."huggingface/token".note = "A read-only fine-grained Hugging Face token with access to the gated repos of llama-models-fetch.";

      environment.systemPackages = [
        (import ./model-status.nix {
            inherit lib pkgs;
            systemd = config.systemd.package;
            inherit dir;
          }
          cfg.files)
      ];

      systemd.tmpfiles.rules = [
        "d ${dir} 0755 root root -"
      ];

      systemd.services.llama-models-fetch = {
        description = "Download and verify the llama-swap model files";
        wantedBy = ["multi-user.target"];
        wants = ["network-online.target"];
        after = ["network-online.target"];
        serviceConfig = {
          Type = "exec";
          RemainAfterExit = true;
          CacheDirectory = "llama-models-fetch";
          CacheDirectoryMode = "0700";
          IPAccounting = true;
          ExecStart = lib.getExe (import ./model-fetch.nix {
              inherit lib pkgs;
              systemd = config.systemd.package;
              tokenFile = config.sauce.secrets."huggingface/token".path;
            }
            cfg.files);
          Restart = "on-failure";
          RestartSec = "5min";
        };
      };
    };
  };
}
