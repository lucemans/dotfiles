let
  default = "v1.0.0";

  builds = {
    "v1.0.0" = {
      version = "1.0.0";
      src = {
        owner = "ggml-org";
        repo = "llama.cpp";
        tag = "v1.0.0";
        hash = "sha256-aYziwYzK9Zj7sopAEsrANhMGs4BO0F2g0cDCGmYLxDA=";
      };
      npmDepsHash = "sha256-0OJIueUN5oD/V2NtVcXTiRW59u2tJIG3OxW8aJ8JDBY=";
      patches = [];
    };
    "b12611" = {
      version = "1.0.0-dev";
      src = {
        owner = "ggml-org";
        repo = "llama.cpp";
        tag = "b12611";
        hash = "sha256-5uAFmAICM75/TncEPw8NMjH9xguhzYYAVjGix7t8nBk=";
      };
      patches = [];
    };
    "v1.1.1" = {
      version = "1.1.1";
      src = {
        owner = "ggml-org";
        repo = "llama.cpp";
        tag = "v1.1.1";
        hash = "sha256-TbaztJwADE4M3BsdAQ/tz44UuzHWDRU6uWZWInzjgLw=";
      };
      patches = [];
    };
  };
in
  {
    lib,
    pkgs,
  }: {
    cpuFlags,
    flashAttnQuants,
  }: let
    build = chunk: let
      package =
        (pkgs.llama-cpp.override {
          cudaSupport = true;
          cpuArchDynamicDispatch = false;
        }).overrideAttrs (old:
          {
            inherit (chunk) version;
            patches = chunk.patches or [];
            src = pkgs.fetchFromGitHub chunk.src;
            cmakeFlags =
              old.cmakeFlags
              ++ map (flag: lib.cmakeBool flag true) cpuFlags
              ++ [(lib.cmakeFeature "GGML_CUDA_FA_QUANTS" flashAttnQuants)]
              ++ lib.optional (!chunk ? npmDepsHash) (lib.cmakeBool "LLAMA_USE_PREBUILT_UI" false);
            doCheck = false;
          }
          // (
            if chunk ? npmDepsHash
            then {inherit (chunk) npmDepsHash;}
            else {
              npmDeps = null;
              buildInputs = old.buildInputs ++ [pkgs.cudaPackages.cuda_nvml_dev];
              nativeBuildInputs = lib.remove pkgs.npmHooks.npmConfigHook old.nativeBuildInputs;
              preConfigure = "";
            }
          ));
    in {
      inherit package;
      server = lib.getExe' package "llama-server";
    };
  in {
    inherit default;
    builds = lib.mapAttrs (_: build) builds;
  }
