{
  lib,
  pkgs,
}: {
  cpuFlags,
  flashAttnQuants,
}: let
  package =
    (pkgs.llama-cpp.override {
      cudaSupport = true;
      cpuArchDynamicDispatch = false;
    }).overrideAttrs (old: {
      version = "1.1.1";
      patches = [];
      src = pkgs.fetchFromGitHub {
        owner = "ggml-org";
        repo = "llama.cpp";
        tag = "v1.1.1";
        hash = "sha256-TbaztJwADE4M3BsdAQ/tz44UuzHWDRU6uWZWInzjgLw=";
      };
      cmakeFlags =
        old.cmakeFlags
        ++ map (flag: lib.cmakeBool flag true) cpuFlags
        ++ [
          (lib.cmakeFeature "GGML_CUDA_FA_QUANTS" flashAttnQuants)
          (lib.cmakeBool "LLAMA_USE_PREBUILT_UI" false)
        ];
      doCheck = false;
      npmDeps = null;
      buildInputs = old.buildInputs ++ [pkgs.cudaPackages.cuda_nvml_dev];
      nativeBuildInputs = lib.remove pkgs.npmHooks.npmConfigHook old.nativeBuildInputs;
      preConfigure = "";
    });
in {
  inherit package;
  server = lib.getExe' package "llama-server";
}
