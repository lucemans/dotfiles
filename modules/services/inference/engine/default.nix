{
  inputs,
  lib,
  pkgs,
}: {
  cpuFlags,
  flashAttnQuants,
  fetch,
  dir ? "/var/lib/llama-models",
}: models: let
  llama-cpp = import ./llama-cpp.nix {inherit lib pkgs;} {inherit cpuFlags flashAttnQuants;};

  llama-swap = let
    version = "283";
    srcHash = "sha256-CnYHrccWRBk+WIBBTkh/ke1dQgKOZGlztJhHTI3a4Fk=";
    vendorHash = "sha256-ESaG4DYGGlK+tPM9qHMcDSI0TLkg+DdMC6E8ik0jxIw=";
    npmDepsHash = "sha256-rns1JU3YdoT9sXIqEXIYQ9pE6j4jba2Ba+WJIyVmRe4=";
    llamaSwapPkgs = inputs.nixpkgs-llama-swap.legacyPackages.${pkgs.stdenv.hostPlatform.system};
  in
    llamaSwapPkgs.llama-swap.overrideAttrs (old: {
      inherit version vendorHash;
      src = llamaSwapPkgs.fetchFromGitHub {
        owner = "mostlygeek";
        repo = "llama-swap";
        tag = "v${version}";
        hash = srcHash;
        leaveDotGit = true;
        inherit (old.src) postFetch;
      };
      # nixpkgs installPhase fails on any binary it does not sort into an output
      excludedPackages = old.excludedPackages ++ ["cmd/svg-generator"];
      passthru =
        old.passthru
        // {
          ui = old.passthru.ui.overrideAttrs (ui: {
            # buildNpmPackage ignores npmDepsHash once npmDeps is built
            npmDeps = llamaSwapPkgs.fetchNpmDeps {
              inherit (ui) src sourceRoot postPatch;
              name = "${ui.pname}-${ui.version}-npm-deps";
              hash = npmDepsHash;
            };
          });
        };
    });

  inheritFrom = weights: src: lib.optionalAttrs (weights ? repo) {inherit (weights) repo rev;} // src;
  fileArgsOf = m: lib.mapAttrs (_: inheritFrom m.weights) (m.fileArgs or {});
  sourcesOf = m: [m.weights] ++ lib.attrValues (fileArgsOf m);

  filesOf = src:
    lib.mapAttrsToList (file: sha256: {
      inherit (src) repo rev;
      inherit file sha256;
      gated = src.gated or false;
      dest = "${dir}/${lib.replaceStrings ["/"] ["--"] src.repo}/${file}";
    }) (src.files or {});

  download = f:
    pkgs.fetchurl {
      url = "https://huggingface.co/${f.repo}/resolve/${f.rev}/${f.file}";
      inherit (f) sha256;
    };

  pathOf = src:
    src.path or (let
      files = filesOf src;
      first = lib.head files;
    in
      if fetch == "runtime"
      then first.dest
      else if lib.length files == 1
      then "${download first}"
      else "${pkgs.linkFarm (lib.replaceStrings ["/"] ["-"] src.repo) (map (f: {
          name = f.file;
          path = download f;
        })
        files)}/${first.file}");

  entry = name: m: let
    alias =
      m.alias or name;
    server =
      if m.server or null == "whisper"
      then lib.getExe' (pkgs.whisper-cpp.override {cudaSupport = true;}) "whisper-server"
      else llama-cpp.servers.${m.server or "default"};
    cmd = lib.concatStringsSep " " (
      [server "--port" "\${PORT}" "--model" (pathOf m.weights)]
      ++ lib.optionals (alias != null) ["--alias" alias]
      ++ lib.concatLists (lib.mapAttrsToList (flag: src: [flag (pathOf src)]) (fileArgsOf m))
      ++ m.args or []
    );
  in
    removeAttrs m ["weights" "fileArgs" "args" "server" "alias" "litellm"] // {inherit cmd;};

  hosted = lib.filterAttrs (_: m: m ? weights) models;
in {
  inherit llama-swap;
  swap = lib.mapAttrs entry hosted;
  files = lib.unique (lib.concatMap (m: lib.concatMap filesOf (sourcesOf m)) (lib.attrValues hosted));
}
