_: {
  flake.nixosModules.qwen3Speech = {
    pkgs,
    inputs,
    ...
  }: let
    port = 8084;
    stateDir = "/var/lib/qwen3-speech";
    name = "qwen3-tts";

    model = "Qwen/Qwen3-TTS-12Hz-1.7B-Base";
    revision = "fd4b254389122332181a7c3db7f27e918eec64e3";

    voices =
      pkgs.lib.filterAttrs (_: preset: preset ? qwen)
      (import ./clones.nix pkgs inputs.inference-data).presets;

    frames = 2048;
    codes = 16 * frames;

    deploy = (pkgs.formats.yaml {}).generate "qwen3-tts-deploy.yaml" {
      model_runner = "v2";
      async_chunk = true;

      connectors.connector_of_shared_memory = {
        name = "SharedMemoryConnector";
        extra = {
          codec_streaming = true;
          connector_get_sleep_s = 0.01;
          connector_get_max_wait_first_chunk = 3000;
          connector_get_max_wait = 300;
          codec_chunk_frames = 25;
          codec_left_context_frames = 72;
          initial_codec_chunk_frames = 1;
          decode_batch_max_size = 4;
        };
      };

      stages = [
        {
          stage_id = 0;
          max_num_seqs = 4;
          gpu_memory_utilization = 0.38;
          trust_remote_code = true;
          enable_prefix_caching = false;
          async_scheduling = true;
          max_num_batched_tokens = 512;
          max_model_len = frames;
          devices = "0";
          output_connectors.to_stage_1 = "connector_of_shared_memory";
          default_sampling_params = {
            temperature = 0.9;
            top_k = 50;
            max_tokens = frames;
            min_tokens = 2;
            repetition_penalty = 1.05;
          };
          silence_ban_frames = 0;
          subtalker_sampling_params = {
            do_sample = true;
            temperature = 0.9;
            top_k = 50;
            top_p = 1.0;
          };
        }
        {
          stage_id = 1;
          dtype = "bfloat16";
          max_num_seqs = 4;
          gpu_memory_utilization = 0.15;
          enforce_eager = false;
          trust_remote_code = true;
          enable_prefix_caching = false;
          async_scheduling = true;
          max_num_batched_tokens = codes;
          max_model_len = codes;
          devices = "0";
          input_connectors.from_stage_0 = "connector_of_shared_memory";
          default_sampling_params = {
            temperature = 0.0;
            top_p = 1.0;
            top_k = -1;
            max_tokens = codes;
            repetition_penalty = 1.0;
          };
        }
      ];
    };
  in {
    hardware.nvidia-container-toolkit.enable = true;

    systemd.tmpfiles.rules = [
      "d ${stateDir}/huggingface 0755 root root -"
      "d ${stateDir}/voices 0755 root root -"
    ];

    virtualisation.oci-containers.containers.qwen3-speech = {
      image = "vllm/vllm-omni:v0.30.0@sha256:fc77cfaac7b1b43c30cbf32eaea214864434c6e0f303e6e9eb9f64104241a994";
      entrypoint = "vllm";
      cmd = [
        "serve"
        model
        "--revision"
        revision
        "--served-model-name"
        name
        "--omni"
        "--host"
        "0.0.0.0"
        "--port"
        (toString port)
        "--deploy-config"
        "/etc/qwen3-tts.yaml"
        "--trust-remote-code"
      ];
      ports = ["127.0.0.1:${toString port}:${toString port}"];
      volumes = [
        "${stateDir}/huggingface:/root/.cache/huggingface"
        "${stateDir}/voices:/voices"
        "${deploy}:/etc/qwen3-tts.yaml:ro"
      ];
      environment.SPEAKER_SAMPLES_DIR = "/voices";
      extraOptions = ["--device=nvidia.com/gpu=all" "--ipc=host"];
    };

    systemd.services.qwen3-speech-voices = {
      description = "Upload the cloned voices to the Qwen3 speech server";
      after = ["docker-qwen3-speech.service"];
      bindsTo = ["docker-qwen3-speech.service"];
      wantedBy = ["docker-qwen3-speech.service"];
      path = [pkgs.curl];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        TimeoutStartSec = "1h";
      };
      script = ''
        until curl --silent --fail http://127.0.0.1:${toString port}/v1/audio/voices > /dev/null; do
          sleep 5
        done
        ${pkgs.lib.concatStrings (pkgs.lib.mapAttrsToList (voice: preset: ''
            curl --silent --show-error --fail \
              --form audio_sample=@${preset.qwen.clip} \
              --form name=${voice} \
              --form consent=luc \
              --form ref_text=\<${pkgs.writeText "${voice}-reference.txt" preset.qwen.text} \
              http://127.0.0.1:${toString port}/v1/audio/voices
          '')
          voices)}
      '';
    };
  };
}
