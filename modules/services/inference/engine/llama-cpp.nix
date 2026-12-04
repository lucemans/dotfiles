{
  lib,
  pkgs,
}: {
  cpuFlags,
  flashAttnQuants,
}: let
  build = patches:
    lib.getExe' ((pkgs.llama-cpp.override {
        cudaSupport = true;
        cpuArchDynamicDispatch = false;
      }).overrideAttrs (old: {
        version = "1.1.1";
        inherit patches;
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
      }))
    "llama-server";

  commit = rev: hash:
    pkgs.fetchpatch {
      url = "https://github.com/ggml-org/llama.cpp/commit/${rev}.patch";
      includes = ["tools/mtmd/*"];
      inherit hash;
    };
in {
  servers = {
    default = build [];
    unlimited-svg = build [
      (commit "fded18153bd88bf080ed10a1ae6d0fb98e798f2f" "sha256-X4aV2t2YtZaVgDt/A0sX/PJcP/TEqcyGQLxdb/EPqwo=")
      (commit "3c21395dea93d2659d92e261558f7827ee690854" "sha256-bH+TSlXFD9n+GQg625/nMG7ajRb7/hTrlLKqNnKiAQQ=")
    ];
  };
}
