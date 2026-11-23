{
  pkgs,
  dir,
  clones,
}: let
  inherit (pkgs) lib;
  inherit (import ../../../network/services.nix) services;

  speech = pkgs.callPackage ./speech-cpp/package.nix {};

  filename = "Haru-4B-F16.gguf";
  file = {
    repo = "sakasegawa/Haru-4B-GGUF";
    rev = "fc026182f7bbfaa0400b2d44358a5e9e327b957f";
    file = filename;
    sha256 = "ea6caae8deccbf58f9b87dd11f893b13dfb96510357393994be94ce4258cc489";
    gated = false;
    dest = "${dir}/sakasegawa--Haru-4B-GGUF/${filename}";
  };

  address = "127.0.0.2";

  # Haru speaks in the voice of a recording of one speaker and needs no transcript, so it takes the clip Fish takes.
  voices =
    lib.mapAttrs (_: preset: (preset.fish or preset.qwen).clip)
    (lib.filterAttrs (name: preset: lib.elem name ["jakob" "jonte"] && (preset ? fish || preset ? qwen)) clones.presets);
  addVoices = lib.concatStrings (lib.mapAttrsToList (name: clip: " --add-voice ${name}=${clip}") voices);
in {
  inherit file;
  swap = {
    cmd = "${speech}/bin/speech serve ${file.dest} --host ${address} --port \${PORT} --cors-origin https://${services.llamaMediabus.name} --cors-origin https://${services.playground.name} --max-seconds 600${addVoices}";
    proxy = "http://${address}:\${PORT}";
    env = ["CUDA_VISIBLE_DEVICES=0"];
    checkEndpoint = "/health";
    ttl = 300;
  };
}
