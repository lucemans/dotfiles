{
  pkgs,
  dir,
}: let
  filename = "ggml-large-v3-turbo-q8_0.bin";
  file = {
    repo = "ggerganov/whisper.cpp";
    rev = "5359861c739e955e79d9a303bcbc70fb988958b1";
    file = filename;
    sha256 = "317eb69c11673c9de1e1f0d459b253999804ec71ac4c23c17ecf5fbe24e259a1";
    gated = false;
    dest = "${dir}/ggerganov--whisper.cpp/${filename}";
  };

  server = pkgs.lib.getExe' (pkgs.whisper-cpp.override {cudaSupport = true;}) "whisper-server";
in {
  inherit file;
  swap = {
    cmd = "${server} --model ${file.dest} --port \${PORT} --inference-path /v1/audio/transcriptions --convert --language auto";
    env = ["CUDA_VISIBLE_DEVICES=1"];
    checkEndpoint = "/health";
    ttl = 300;
  };
}
