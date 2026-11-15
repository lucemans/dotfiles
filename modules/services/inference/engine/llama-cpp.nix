let
  default = "v0.8.0";

  builds = {
    # Flint (#30928), DeepSeek-V4.1-Flash (#31086) and LFM3 need at least this release.
    "v0.8.0" = {
      version = "0.8.0";
      src = {
        owner = "ggml-org";
        repo = "llama.cpp";
        tag = "v0.8.0";
        hash = "sha256-WQAtD8Hos6fEtgPQId7nZiLGyP4asAMKJYEXZid1nqc=";
      };
      npmDepsHash = "sha256-XLtEZsSFdk+2SyfXzBp8HQ2e27PQPpDCn1YjePU1/9w=";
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
        }).overrideAttrs (old: {
          inherit (chunk) version npmDepsHash;
          patches = chunk.patches or [];
          src = pkgs.fetchFromGitHub chunk.src;
          cmakeFlags =
            old.cmakeFlags
            ++ map (flag: lib.cmakeBool flag true) cpuFlags
            ++ [(lib.cmakeFeature "GGML_CUDA_FA_QUANTS" flashAttnQuants)];
          doCheck = false;
        });
    in {
      inherit package;
      server = lib.getExe' package "llama-server";
    };
  in {
    inherit default;
    builds = lib.mapAttrs (_: build) builds;
  }
