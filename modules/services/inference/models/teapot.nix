{teapotModels, ...}: {
  _module.args = {
    teapotModels = {
      "qwen3.6-35b-a3b" = {
        litellm.model_info = {
          input_cost_per_token = 0.0000002;
          mode = "chat";
          output_cost_per_token = 0.0000002;
        };
        weights.path = "/var/lib/llama-models/Qwen3.6-35B-A3B-UD-Q4_K_XL.gguf";
        args = [
          "--ctx-size 131072"
          "--flash-attn on"
          "--cache-type-k q8_0"
          "--cache-type-v q8_0"
          "--jinja"
          "--temp 1.0"
          "--top-p 0.95"
          "--top-k 20"
          "--min-p 0.0"
          "--parallel 1"
          "--no-ui"
        ];
        ttl = 900;
        concurrencyLimit = 10;
      };

      "clef-flash" = {
        litellm.model_name = "clef-flash";
        litellm.model_info = {
          mode = "decisions";
        };
        weights = {
          repo = "ggml-org/Clef-Flash-GGUF";
          rev = "4a192915ef971886004b5b13294f2b4c7a7fc39d";
          files."Clef-Flash-Q4_K_M.gguf" = "fd3e90605e8103307dca37cb5a8cdb036267e2fe3cb2d908d80a8ceb9ec0638c";
        };
        fileArgs."--mmproj".files."mmproj-Clef-Flash-Q8_0.gguf" = "3fbc646617c56c35ba48e06f0fbe8693a83bde49eb31e2a3bf59ba0a308c9e25";
        args = [
          "--ctx-size 8192"
          "--batch-size 8192"
          "--ubatch-size 8192"
          "--flash-attn on"
          "--parallel 1"
          "--no-ui"
        ];
        ttl = 900;
        concurrencyLimit = 32;
      };

      "kev-4b" = {
        litellm.model_name = "kev-4b";
        litellm.model_info = {
          mode = "decisions";
        };
        weights = {
          repo = "ggml-org/Kev-4B-GGUF";
          rev = "f4624b6bb7072f1bab726a622c1cad3f96030b9e";
          files."Kev-4B-Q8_0.gguf" = "7c2ebed90560522c2801389db482ac1dc4c36d828f201f6074c1d60e433948da";
        };
        args = [
          "--ctx-size 8192"
          "--batch-size 2048"
          "--ubatch-size 2048"
          "--flash-attn on"
          "--parallel 1"
          "--no-ui"
        ];
        ttl = 900;
        concurrencyLimit = 32;
      };

      "d1-2b" = {
        litellm.model_name = "d1-2b";
        litellm.model_info = {
          mode = "decisions";
        };
        weights = {
          repo = "LiquidAI/d1-2B-GGUF";
          rev = "4a181094d1b6addfaa3a0956f78e7ab2aa406a0c";
          files."d1-2B-Q8_0.gguf" = "073313d92b53b0ac8193db6e906cb3c78a98183d244b15b7b8f5426115c6738c";
        };
        fileArgs."--mmproj".files."mmproj-d1-2B-Q8_0.gguf" = "62cc6d74fd1e5b1d6b48518566bf4c0cfd2468079a0c096ea323b74eed01e0d1";
        args = [
          "--ctx-size 8192"
          "--batch-size 8192"
          "--ubatch-size 8192"
          "--flash-attn on"
          "--parallel 1"
          "--no-ui"
        ];
        ttl = 900;
        concurrencyLimit = 32;
      };

      "embeddinggemma-2" = {
        litellm.model_info = {
          input_cost_per_token = 0.00000005;
          mode = "embedding";
        };
        weights = {
          repo = "ggml-org/embeddinggemma-2-GGUF";
          rev = "bfcd298762cc34d0357ece5ebdd31791a3a374d8";
          files."embeddinggemma-2-Q8_0.gguf" = "2188ac1deca4b77dffefd603c2776a9d76d9d74ec01841392982ebb840b09135";
        };
        args = [
          "--embeddings"
          "--ctx-size 8192"
          "--batch-size 8192"
          "--ubatch-size 8192"
          "--parallel 1"
          "--no-ui"
        ];
      };

      "spark-x2.6-4b" = {
        litellm.model_info = {
          input_cost_per_token = 0.00000005;
          mode = "chat";
          output_cost_per_token = 0.00000005;
        };
        weights = {
          repo = "XHToken/Spark-X2.6-4B-GGUF";
          rev = "83b47fda018fd14f51aa63341f78266f628af5a5";
          files."Spark-X2.6-4B-Q8_0.gguf" = "145c2aa606820663f26ad530b8fc141ed885e2e9ca29f9be7c3bfe8931d58b81";
        };
        args = [
          "--ctx-size 16384"
          "--flash-attn on"
          "--jinja"
          "--parallel 2"
          "--no-ui"
        ];
        ttl = 600;
        concurrencyLimit = 4;
      };
      "titlegen" = {
        litellm.model_info = {
          input_cost_per_token = 0.00000005;
          mode = "chat";
          output_cost_per_token = 0.00000005;
        };
        weights = {
          repo = "unsloth/Qwen3-4B-Instruct-2507-GGUF";
          rev = "a06e946bb6b655725eafa393f4a9745d460374c9";
          files."Qwen3-4B-Instruct-2507-Q4_K_M.gguf" = "3605803b982cb64aead44f6c1b2ae36e3acdb41d8e46c8a94c6533bc4c67e597";
        };
        args = [
          "--gpu-layers all"
          "--split-mode none"
          "--ctx-size 16384"
          "--flash-attn on"
          "--reasoning off"
          "--kv-unified"
          "--jinja"
          "--temp 0.1"
          "--top-k 50"
          "--repeat-penalty 1.1"
          "--grammar-file ${./grammars/title.gbnf}"
          "--parallel 2"
          "--no-ui"
        ];
        ttl = 0;
        concurrencyLimit = 4;
      };
      "summarizer" = {
        litellm.model_info = {
          input_cost_per_token = 0.00000005;
          mode = "chat";
          output_cost_per_token = 0.00000005;
        };
        weights = {
          repo = "LiquidAI/LFM3-1.7B-GGUF";
          rev = "bad5729bba61d076fff20d2548e62526665af215";
          files."LFM3-1.7B-Q8_0.gguf" = "8f6b24182258205e9e01e21f1f24a1f208c1e8115578825d202ce39976af20b6";
        };
        args = [
          "--gpu-layers all"
          "--split-mode none"
          "--ctx-size 32768"
          "--flash-attn on"
          "--jinja"
          "--kv-unified"
          "--reasoning off"
          "--temp 0.3"
          "--grammar-file ${./grammars/summary.gbnf}"
          "--parallel 2"
          "--no-ui"
        ];
        ttl = 0;
        concurrencyLimit = 4;
      };

      "piper" = {
        litellm.model_info = {
          health_check_voice = "glados-original";
          input_cost_per_character = 0.000001;
          mode = "audio_speech";
        };
        litellm.litellm_params.api_base = "http://127.0.0.1:8083/v1";
      };
    };
  };

  flake.nixosModules.teapotInference = {
    self,
    inputs,
    lib,
    pkgs,
    ...
  }: let
    engine = import ../engine {inherit inputs lib pkgs;} {
      cpuFlags = [
        "GGML_SSE42"
        "GGML_AVX"
        "GGML_F16C"
        "GGML_FMA"
        "GGML_AVX2"
        "GGML_BMI2"
        "GGML_AVX_VNNI"
      ];
      flashAttnQuants = "q8_0-q8_0;f16-f16";
    };

    served = engine teapotModels;
  in {
    imports = [self.nixosModules.llamaModelFetch];

    llamaModels.files = served.files;

    environment.systemPackages = with pkgs; [
      llmfit
    ];

    services.llama-swap = {
      enable = true;
      package = served.llama-swap;
      listenAddress = "127.0.0.1";
      port = 8081;

      settings = {
        healthCheckTimeout = 300;

        models = served.swap;

        groups.local-gpu = {
          swap = true;
          exclusive = true;
          members = [
            "qwen3.6-35b-a3b"
            "clef-flash"
            "kev-4b"
            "spark-x2.6-4b"
          ];
        };

        groups.smol = {
          swap = false;
          exclusive = false;
          persistent = true;
          members = [
            "titlegen"
            "summarizer"
            "d1-2b"
          ];
        };

        groups.embedding = {
          swap = false;
          exclusive = false;
          persistent = true;
          members = ["embeddinggemma-2"];
        };
      };
    };
  };
}
