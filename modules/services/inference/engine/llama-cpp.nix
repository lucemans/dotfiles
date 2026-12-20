{
  lib,
  pkgs,
}: {
  cpuFlags,
  flashAttnQuants,
}: let
  build = {
    version,
    tag,
    hash,
    patches ? [],
  }:
    lib.getExe' ((pkgs.llama-cpp.override {
        cudaSupport = true;
        cpuArchDynamicDispatch = false;
      }).overrideAttrs (old: {
        inherit version patches;
        src = pkgs.fetchFromGitHub {
          owner = "ggml-org";
          repo = "llama.cpp";
          inherit tag hash;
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

  release = {
    version = "1.1.1";
    tag = "v1.1.1";
    hash = "sha256-TbaztJwADE4M3BsdAQ/tz44UuzHWDRU6uWZWInzjgLw=";
  };
in {
  servers = {
    default = build release;
    unlimited-svg = build (release
      // {
        patches = [
          (commit "fded18153bd88bf080ed10a1ae6d0fb98e798f2f" "sha256-X4aV2t2YtZaVgDt/A0sX/PJcP/TEqcyGQLxdb/EPqwo=")
          (commit "3c21395dea93d2659d92e261558f7827ee690854" "sha256-bH+TSlXFD9n+GQg625/nMG7ajRb7/hTrlLKqNnKiAQQ=")
        ];
      });
    b13514 = build {
      version = "13514";
      tag = "b13514";
      hash = "sha256-/ho25H5tWyrCHcssxI5N7UNFhUsX17fUacHV3RXgYX8=";
    };
  };
}
