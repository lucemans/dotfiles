pkgs: let
  python = pkgs.python3Packages;

  torchfcpe = python.buildPythonPackage rec {
    pname = "torchfcpe";
    version = "0.0.4";
    format = "wheel";
    src = python.fetchPypi {
      inherit pname version format;
      dist = "py3";
      python = "py3";
      hash = "sha256-8ELEY9hQ12xvSJmguE8LaUu1YK3wX03pUQl6dW0XRy0=";
    };
    propagatedBuildInputs = with python; [torch torchaudio numpy einops local-attention];
    doCheck = false;
  };

  applioSource = pkgs.fetchFromGitHub {
    owner = "IAHispano";
    repo = "Applio";
    rev = "55fe0b976a6990bb75261c32ccecf6bfca3198f1";
    hash = "sha256-ITFZqe9Qm/O7O5ZXbHLwVdzhifd8l6fmf1Jc49VJdf4=";
  };

  applio = pkgs.runCommand "applio-inference" {} ''
    mkdir -p $out
    cp -r ${applioSource}/rvc $out/rvc
    chmod -R u+w $out/rvc
    mkdir -p $out/rvc/models/embedders/contentvec $out/rvc/models/predictors
    ln -s ${pkgs.fetchurl {
      url = "https://huggingface.co/IAHispano/Applio/resolve/main/Resources/embedders/contentvec/pytorch_model.bin";
      hash = "sha256-2N1ADgVN305r512rWiVJ23SMyZ51agl8SWwJn2WkhU4=";
    }} $out/rvc/models/embedders/contentvec/pytorch_model.bin
    ln -s ${pkgs.fetchurl {
      url = "https://huggingface.co/IAHispano/Applio/resolve/main/Resources/embedders/contentvec/config.json";
      hash = "sha256-Ld3gY7eV042QUachWgkv7PTP4Ui1QlHjjeUdiNNWiYs=";
    }} $out/rvc/models/embedders/contentvec/config.json
    ln -s ${pkgs.fetchurl {
      url = "https://huggingface.co/IAHispano/Applio/resolve/main/Resources/predictors/rmvpe.pt";
      hash = "sha256-bWIhX0MG48ongkYYhgcgnwmvPcd+1CMu/dBpeYxOwZM=";
    }} $out/rvc/models/predictors/rmvpe.pt
  '';

  source = pkgs.runCommand "rvc-source-voice" {} ''
    mkdir -p $out
    ln -s ${pkgs.fetchurl {
      url = "https://huggingface.co/rhasspy/piper-voices/resolve/main/en/en_US/lessac/high/en_US-lessac-high.onnx";
      hash = "sha256-TKv3w6Y4AXE380oVFlIgMtT+PzgiioQ8ybdk3cvNngk=";
    }} $out/voice.onnx
    ln -s ${pkgs.fetchurl {
      url = "https://huggingface.co/rhasspy/piper-voices/resolve/main/en/en_US/lessac/high/en_US-lessac-high.onnx.json";
      hash = "sha256-20K5fZhZ8le8FWG47ZgOf7I5hAIFCnTd1svskxqSQS8=";
    }} $out/voice.onnx.json
  '';

  stream = pkgs.writers.writePython3Bin "rvc-stream" {
    libraries =
      [torchfcpe (python.toPythonModule pkgs.piper-tts)]
      ++ (with python; [
        faiss
        librosa
        local-attention
        numpy
        scipy
        soundfile
        soxr
        torch
        torchaudio
        torchcrepe
        transformers
        wget
      ]);
    flakeIgnore = ["E501"];
  } (builtins.readFile ./stream.py);

  live = pkgs.writers.writePython3Bin "rvc-live" {
    libraries =
      [torchfcpe]
      ++ (with python; [
        faiss
        librosa
        local-attention
        noisereduce
        numpy
        scipy
        soundfile
        soxr
        torch
        torchaudio
        torchcrepe
        transformers
        wget
        webrtcvad
      ]);
    flakeIgnore = ["E501"];
  } (builtins.readFile ./live.py);

  rate = 48000;

  mkVoice = {
    name,
    archive,
    model,
    index,
    pitch,
  }: let
    voice =
      pkgs.runCommand "${name}-rvc-voice" {
        nativeBuildInputs = [pkgs.unzip];
      } ''
        mkdir -p $out
        unzip -j ${pkgs.fetchurl archive} -d $out
      '';

    applioEnv = ''
      cache=''${XDG_CACHE_HOME:-$HOME/.cache}/rvc
      mkdir -p "$cache"
      cd ${applio}
      export PYTHONPATH=${applio} HF_HOME=$cache NUMBA_CACHE_DIR=$cache
    '';
  in {
    stream = pkgs.writeShellApplication {
      name = "${name}-stream";
      runtimeInputs = [stream];
      text = ''
        ${applioEnv}
        exec rvc-stream \
          ${voice}/${model} \
          ${voice}/${index} \
          ${toString pitch} \
          ${source}/voice.onnx \
          ${toString rate}
      '';
    };

    live = pkgs.writeShellApplication {
      name = "${name}-live";
      runtimeInputs = [live pkgs.pipewire];
      text = ''
        ${applioEnv}
        exec rvc-live ${voice}/${model} ${voice}/${index} ${toString pitch} "$1"
      '';
    };
  };
in {
  inherit rate;

  ada = mkVoice {
    name = "ada";
    archive = {
      url = "https://huggingface.co/AIEnhanceVoices/ADASatisfactory/resolve/main/ADASatisfactory.zip";
      hash = "sha256-3m1FN9kADt0n3FhXfN0DaGkfHrYig68vYTmkw2XzeUk=";
    };
    model = "ADASatisfactory.pth";
    index = "ADASatisfactory.index";
    pitch = 0;
  };

  elmo = mkVoice {
    name = "elmo";
    archive = {
      url = "https://huggingface.co/YourLocalWorm/SesameSteetmodels/resolve/main/ElmoLCV1_485e_7275s.zip";
      hash = "sha256-vfVfk+eT7JCxuS5d33xZxbW4KD7OGhIffOpNLqCx9ZI=";
    };
    model = "ElmoLCV1_485e_7275s.pth";
    index = "ElmoLCV1.index";
    pitch = 16;
  };
}
