{
  pkgs,
  dir,
  python,
}: let
  inherit (pkgs) lib;

  repo = "Cactus-Compute/mirage";
  rev = "3d03cee88c0acbe4e71b94b567ab14e6e55f40c9";
  modelDir = "${dir}/${lib.replaceStrings ["/"] ["--"] repo}";

  hashes = {
    "mirage.cact" = "4249a0f7515272ff76b9414bec17d7e7daf84b15b66c7fb4f17fce1e66f9f237";
  };

  engineVersion = "4.2.2";
  engine = pkgs.stdenv.mkDerivation {
    pname = "cactus-engine";
    version = engineVersion;

    src = pkgs.fetchurl {
      url = "https://huggingface.co/Cactus-Compute/cactus/resolve/7a7cdaecce37d83bea9060a1b8be81daba02c00c/releases/${engineVersion}/python/cactus_runtime-${engineVersion}-py3-none-manylinux2014_x86_64.whl";
      sha256 = "b4dd0d35c755825046cb35590f340d55acdae2b1521dccc571349049446a5944";
    };

    dontUnpack = true;
    nativeBuildInputs = [pkgs.unzip pkgs.autoPatchelfHook];
    buildInputs = [pkgs.glibc];

    installPhase = ''
      mkdir -p $out/lib
      unzip -j $src cactus/libcactus.so -d $out/lib
    '';
  };
in {
  files =
    lib.mapAttrsToList (file: sha256: {
      inherit repo rev file sha256;
      gated = false;
      dest = "${modelDir}/${file}";
    })
    hashes;

  swap = {
    cmd = "${python}/bin/python ${./mirage-server.py} --library ${engine}/lib/libcactus.so --weights ${modelDir}/mirage.cact --port \${PORT}";
    env = [
      "HF_HUB_OFFLINE=1"
      "PYTHONDONTWRITEBYTECODE=1"
    ];
    checkEndpoint = "/health";
    ttl = 300;
  };
}
