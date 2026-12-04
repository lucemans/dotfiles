{
  pkgs,
  dir,
}: let
  inherit (pkgs) lib;

  repo = "mistralai/Mistral-Multimodal-Embed-1B";
  rev = "bfdaf7bd6fd65a1c3c5cbb3cecf884ce153751ff";
  modelDir = "${dir}/${lib.replaceStrings ["/"] ["--"] repo}";

  hashes = {
    "config.json" = "f8306d1cbdb96398bb60968cc9077f50b6b398c1a3d8c4812493248249b6fe65";
    "configuration_mistral_contrastive.py" = "1e66800303b96941504458cb4704c9e658d7d9439795ae58810c538206d4b5b5";
    "image_processing_mistral_contrastive.py" = "a0a3f9da6d57882ee85efdec879272e693d066b1a715d577bdfa0ada270e5098";
    "image_transforms.py" = "b1c0e9097bd99bc61200b321c97d3154fb962a88f34d7a4f5a7028ef0230fd45";
    "modeling_mistral_contrastive.py" = "bfffb4d59837780fb2ba188c673549ba1bffa16d583c9e9a8692fd2d233457fe";
    "model.safetensors" = "e1ce98fbbe92b6110f5ce54a6e3dcc80d045f0b85409c63fae2358eb36e00641";
    "preprocessor_config.json" = "045023a7b8ed56ffe6d284223e0fcaf8920076e4d4157f588fb154d8d6c24ab4";
    "special_tokens_map.json" = "519458cfd4f17687d907ac4b50d8e2fc7aef5dd3b8e92ff340988b96539264af";
    "tokenizer.json" = "4cf03ba7a9f5527b5fb6f948b14d683a17a12e152ff9c7195aef3964b2e98471";
    "tokenizer_config.json" = "a55e663ce45dd79e88cf0360c67d6c37735851b3b77b9cb149ee22615e80a98a";
  };

  python =
    (pkgs.python3.override {
      packageOverrides = self: _: {
        torch = self.torch-bin;
        torchvision = self.torchvision-bin;
      };
    }).withPackages (ps:
      with ps; [
        fastapi
        numpy
        opencv4
        pillow
        torch
        torchvision
        transformers
        uvicorn
      ]);
in {
  files =
    lib.mapAttrsToList (file: sha256: {
      inherit repo rev file sha256;
      gated = false;
      dest = "${modelDir}/${file}";
    })
    hashes;

  swap = {
    cmd = "${python}/bin/python ${./clipstral-server.py} --model-dir ${modelDir} --port \${PORT}";
    env = [
      "CUDA_VISIBLE_DEVICES=1"
      "HF_HUB_OFFLINE=1"
      "TRANSFORMERS_OFFLINE=1"
    ];
    checkEndpoint = "/health";
    ttl = 300;
  };
}
