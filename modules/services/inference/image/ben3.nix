{
  pkgs,
  dir,
}: let
  inherit (pkgs) lib;

  repo = "PramaLLC/BEN3";
  rev = "7b3e49e2b12e5ea3fc18ca52a410dc9fe3e9f538";
  modelDir = "${dir}/${lib.replaceStrings ["/"] ["--"] repo}";

  hashes = {
    "ben3.pth" = "9cdac727cb8df75158fc996af8c311b5f61590e638710b6b8af3c6eee4f90e97";
    "ben3.py" = "a59ae9e429558212fb77e44c691b3c6b7d2385c1efc1b27fc4ee7e5271a1c469";
  };

  python =
    (pkgs.python3.override {
      packageOverrides = self: _: {
        torch = self.torch-bin;
      };
    }).withPackages (ps:
      with ps; [
        fastapi
        numpy
        opencv4
        pillow
        python-multipart
        torch
        transformers
        uvicorn
      ]);
in {
  inherit python;

  files =
    lib.mapAttrsToList (file: sha256: {
      inherit repo rev file sha256;
      gated = false;
      dest = "${modelDir}/${file}";
    })
    hashes;

  swap = {
    cmd = "${python}/bin/python ${./ben3-server.py} --model-dir ${modelDir} --port \${PORT}";
    env = [
      "CUDA_VISIBLE_DEVICES=1"
      "HF_HUB_OFFLINE=1"
      "TRANSFORMERS_OFFLINE=1"
      "PYTHONDONTWRITEBYTECODE=1"
    ];
    checkEndpoint = "/health";
    ttl = 300;
  };
}
