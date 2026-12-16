{
  pkgs,
  dir,
  swapPort,
  voice,
}: let
  inherit (pkgs) lib;

  source = pkgs.applyPatches {
    name = "fish-realtime";
    src = pkgs.fetchFromGitHub {
      owner = "fishaudio";
      repo = "fish-realtime";
      rev = "77c02fe7700a3cb8cfcd1a04fc7c3d2ada083429";
      hash = "sha256-4oH148AZtLVYARJr9M8Eb1g5QHbyqtW45zEjRVMko0Q=";
    };
    # llama-server takes the voice clip of /v1/audio/speech as speaker_ref_b64 and speaker_ref_text, not as ref_audio and ref_text
    patches = [./fish-realtime-speaker-ref.patch];
  };

  python =
    (pkgs.python3.override {
      packageOverrides = self: _: {
        torch = self.torch-bin;
      };
    }).withPackages (ps:
      with ps; [
        aiohttp
        av
        huggingface-hub
        numpy
        safetensors
        soxr
        torch
        transformers
      ]);

  repo = "fishaudio/realtime1-mini-atd";
  rev = "74fd4dba04ac608d2e1594d04a9fd9281aa30bb9";
  modelDir = "${dir}/${lib.replaceStrings ["/"] ["--"] repo}";

  hashes = {
    "audio_encoder_fish_atd.py" = "97f95042f65e61628924780d7c1d30c9066f78a85b1ef34aef7a7e49140efd81";
    "audio_mel.py" = "3148a46e6cb26d8b8853133ba3056f8d923d21f87d8fc929986d6ff1fedc1719";
    "config.json" = "b12197824f0c3e416b1a9ac87f03094b73baebe63bc1a2e39f8de1db0a397a79";
    "configuration_fish_atd.py" = "d28e3bbe3163f5d3d5e18928d815f05ae7a64ed21e6a21f3307d1b0eb95c8943";
    "decode_chain.py" = "26b78a8990e173579e00be7c61370380e808aede372646263a969df1f5afd1ed";
    "mel_calibration.json" = "542feac35e0097d1ad200d715d8b4bb8e6537ea1706d308a22a44501e4a10dd9";
    "model-00001-of-00002.safetensors" = "df1789e5ce032198cb610253147c4fb11b588cb4847e2dc99f7eb8dab81282cb";
    "model-00002-of-00002.safetensors" = "b154c0d7de87c9cba3b47443f1999dd137e5722abfe7260a1ded81fc7051305e";
    "model.safetensors.index.json" = "10e1309b3119aa44315646fc9066e9cc2bcb0594230f3d502a46624694b712ab";
    "modeling_fish_atd.py" = "f7dcf9d030e632aca064502e8a5a1d38a4745b25bc3328855c32455a739259f7";
    "streaming_engine.py" = "ced1f27f5132ee7b7a19154f413a97c74ee5a303ac9170ce925e9f27e34e77a4";
    "tokenizer.json" = "a4a05e95d9a9b1ade6d108dc001bf7fd191eea4421cbcdbd8c33bb9bce5fc125";
    "tokenizer_config.json" = "80b574bd9d458dcd59f4a08052ef49e5cd9462bbd042ea641aa3377bd5c1d2fd";
  };

  swapUrl = "127.0.0.1:${toString swapPort}";
  env = [
    "PYTHONPATH=${source}/realtime"
    "PYTHONDONTWRITEBYTECODE=1"
  ];
  # fish_duplex reads the transcript of --voice from the .txt beside it, which keeps the text out of the llama-swap command line
  voiceArg = lib.optionalString (voice != null) " --voice ${pkgs.linkFarm "fish-realtime-voice" [
    {
      name = "voice.wav";
      path = voice.clip;
    }
    {
      name = "voice.txt";
      path = pkgs.writeText "voice.txt" voice.text;
    }
  ]}/voice.wav";
  # an open call holds one llama-swap request on each server, so its per-model limit has to match the servers' own
  maxSessions = 1;

  duplex = ttsModel: {
    cmd = lib.concatStringsSep " " [
      "${python}/bin/python -m fish_duplex.server --port \${PORT} --max-sessions ${toString maxSessions}"
      "--atd-url ws://${swapUrl}/upstream/realtime1-mini-atd/v1/atd/session"
      "--thinker-url http://${swapUrl}/v1 --thinker-model realtime1-mini-thinker"
      "--tts-url http://${swapUrl}/v1 --tts-model ${ttsModel} --tts-concurrency 1${voiceArg}"
    ];
    proxy = "http://127.0.0.1:\${PORT}";
    concurrencyLimit = maxSessions;
    inherit env;
    checkEndpoint = "/health";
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
    "realtime1-mini-atd" = {
      cmd = "${python}/bin/python -m atd_server.server --model ${modelDir} --port \${PORT} --max-sessions ${toString maxSessions}";
      proxy = "http://127.0.0.1:\${PORT}";
      concurrencyLimit = maxSessions;
      env =
        env
        ++ [
          "CUDA_VISIBLE_DEVICES=1"
          "HF_HUB_OFFLINE=1"
          "TRANSFORMERS_OFFLINE=1"
          # torch 2.13 swaps some CUDA ops for Triton kernels compiled at runtime, which the llama-swap unit cannot build or load (no compiler, noexec cache); this keeps the plain CUDA ops
          "TORCH_DISABLE_NATIVE_JIT=1"
        ];
      checkEndpoint = "/health";
    };
    "fish-duplex" = duplex "s2-pro";
    "fish-duplex-zonos" = duplex "zonos3-mini";
  };
}
