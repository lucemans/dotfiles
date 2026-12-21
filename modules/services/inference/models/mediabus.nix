{
  inputs,
  mediabusModels,
  ...
}: {
  _module.args = {
    mediabusModels =
      {
        "qwen3.6-35b-a3b" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_reasoning = true;
            supports_vision = true;
          };
          weights = {
            repo = "unsloth/Qwen3.6-35B-A3B-GGUF";
            rev = "a483e9e6cbd595906af30beda3187c2663a1118c";
            files."Qwen3.6-35B-A3B-UD-Q4_K_XL.gguf" = "707a55a8a4397ecde44de0c499d3e68c1ad1d240d1da65826b4949d1043f4450";
          };
          fileArgs."--mmproj".files."mmproj-F16.gguf" = "8971ee4f331ff0a4c609374f32984b3d4e6dc086c0aa35f1d637fad1829e887f";
          fileArgs."--model-draft" = {
            repo = "aminya/Qwen3.6-35B-A3B-DFlash2-GGUF";
            rev = "1e26e3499d865b9d2fc55e019d65b3f0e8ab6846";
            files."Qwen3.6-35B-A3B-DFlash2-Q8_0.gguf" = "69bc81f5344dfeb67bcfc09277dd9617500fca1823f72e6e08d5df92e73a8b44";
          };
          args = [
            "--ctx-size 98304"
            "--n-gpu-layers 999"
            "--flash-attn on"
            "--spec-type draft-dflash"
            "--spec-draft-n-max 8"
            "--spec-draft-n-ubatch 512"
            "--cache-type-k q4_0"
            "--cache-type-v q4_0"
            "--jinja"
            "--temp 0.7"
            "--top-p 0.95"
            "--top-k 20"
            "--min-p 0.0"
            "--parallel 1"
            "--repeat-penalty 1.12"
            "--repeat-last-n 256"
          ];
          ttl = 900;
          concurrencyLimit = 2;
        };
        "qwen4-35b-a3b" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_reasoning = true;
            supports_vision = true;
          };
          weights = {
            repo = "unsloth/Qwen4-35B-A3B-GGUF";
            rev = "85a51187d937d87d799be9a10fa30732ee31432c";
            files = {
              "UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf" = "c70ce391c1a6bb464837e52c5c5648292cb48b7ab38fb01b2238ed0676b97cb8";
              "UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-00002-of-00002.gguf" = "419b93856e79a6f2338160d98d3b6b75042c57786af92c3010405b7b808dc4b4";
            };
          };
          fileArgs."--mmproj".files."mmproj-BF16.gguf" = "db3ccef727493272bd338ca87a3e186caaf5fe442118de1c561f7e07ac15a70e";
          args = [
            "--split-mode layer"
            "--ctx-size 262144"
            "--flash-attn on"
            "--cache-type-k q4_0"
            "--cache-type-v q4_0"
            "--jinja"
            "--temp 1.0"
            "--top-p 0.95"
            "--top-k 20"
            "--min-p 0.0"
            "--presence-penalty 0.0"
            "--repeat-penalty 1.0"
            "--parallel 2"
            "--reasoning-budget 24576"
            "--n-predict 32768"
          ];
          ttl = 900;
          concurrencyLimit = 2;
        };
        "qwen4-35b-a3b-gsq" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_reasoning = true;
            supports_vision = true;
          };
          weights = {
            repo = "ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF";
            rev = "5ad37d0645bfce69cab202c1077fad1243e25bed";
            files."Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-00001-of-00002.gguf" = "6c9edd5ee7913f23bb57160408b0f9c7acf9d92354b84dcaba7bdbc0a0e5b033";
          };
          fileArgs."--ple".files."ngram/Qwen4-35B-A3B-ngram-BF16.gguf" = "7acac59cc1bc60d702b85cb99bee81f9912a011b91e6051f836af5d45f70ad49";
          fileArgs."--mmproj".files."mmproj-Qwen4-35B-A3B-BF16.gguf" = "93d26db1c905ea7fe0635cd85ff7622c477b94dc5d6fbe3f9926a14ad123d69a";
          args = [
            # "--gpu-layers 99"
            # "--main-gpu 0"
            "--split-mode layer"
            "--ctx-size 262144"
            "--flash-attn on"
            "--cache-type-k q4_0"
            "--cache-type-v q4_0"
            "--spec-type draft-mtp"
            "--spec-draft-n-max 3"
            "--jinja"
            "--temp 1.0"
            "--top-p 0.95"
            "--top-k 20"
            "--min-p 0.0"
            "--presence-penalty 0.0"
            "--repeat-penalty 1.0"
            "--parallel 2"
            "--kv-unified"
          ];
          ttl = 900;
          concurrencyLimit = 2;
        };
        "qwen4-35b-a3b-obliterated" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_reasoning = true;
          };
          weights = {
            repo = "OBLITERATUS/Qwen4-35B-A3B-OBLITERATED";
            rev = "f0e908ccd78b6138c1282bf95c45c3750c72a148";
            files."gguf/Qwen4-35B-A3B-OBLITERATED-Q4_K_M.gguf" = "e5af2a09952a692de0b534f4bbc9569f5a60efb4cf0928aa0d745f43c01081fa";
          };
          args = [
            "--split-mode layer"
            "--load-mode none"
            "--ctx-size 262144"
            "--flash-attn on"
            "--cache-type-k q4_0"
            "--cache-type-v q4_0"
            "--jinja"
            "--temp 0.7"
            "--top-p 0.95"
            "--top-k 0"
            "--min-p 0.08"
            "--presence-penalty 0.0"
            "--repeat-penalty 1.0"
            "--parallel 1"
          ];
          ttl = 900;
          concurrencyLimit = 2;
        };
        "realtime1-mini-thinker" = {
          server = "b13514";
          weights = {
            repo = "ggml-org/Realtime1-Mini-Thinker-GGUF";
            rev = "06902aba731361f593257b4497de1952aa096f28";
            files."Realtime1-Mini-Thinker-Q4_K_M.gguf" = "4290ee0e81d94d2d62c89cede114da99d5d422ae9712ad3da20236a03dde6784";
          };
          fileArgs."--mmproj".files."mmproj-Realtime1-Mini-Thinker-Q8_0.gguf" = "178e689d1c161ab8f84b721759655af03d58a98b1802d08d43a8758550e4a76c";
          args = [
            "--load-mode none"
          ];
          env = ["CUDA_VISIBLE_DEVICES=0"];
          ttl = 900;
        };
        "s2-pro" = {
          weights = {
            repo = "ggml-org/s2-pro-GGUF";
            rev = "9328989ae2daa49da5ae2da76d63c75a06f26c25";
            files."s2-pro-Q8_0.gguf" = "b7dc9183a192b2a0314d938fa7ead37ed8527fd55800d213681a8fdd07be21d6";
          };
          fileArgs."--mmproj".files."mmproj-s2-pro-BF16.gguf" = "ecb53fd8d0ca3df51b92983bbb5b69da2589a1e30dceb3da02dd5c04f16ab883";
          env = ["CUDA_VISIBLE_DEVICES=1"];
        };
        "zonos3-mini" = {
          weights = {
            repo = "ggml-org/ZONOS3-Mini-GGUF";
            rev = "932e429e3c75b5eda8325bf9c21f6c3d2b3059e2";
            files."ZONOS3-Mini-Q8_0.gguf" = "60568efc88e2f9231f4f5c061e246421f575986642d72ab9ae68f77d6cf76be4";
          };
          fileArgs."--mmproj".files."mmproj-ZONOS3-Mini-F32.gguf" = "aeeb92325b4b6927bef656390b78e1246148065f947d8b59c2663557a809414d";
          env = ["CUDA_VISIBLE_DEVICES=1"];
        };
        "qwen3-8b-dflash" = {
          weights = {
            repo = "ggml-org/Qwen3-8B-GGUF";
            rev = "bbd9eb5efae3fd6d45dd620650916346d7cecc67";
            files."Qwen3-8B-Q8_0.gguf" = "2f98cff159bcdf01431829406d43363ccacb76ed6b76d18bd9d6ab20976792c0";
          };
          fileArgs."--model-draft".files."dflash-Qwen3-8B-Q8_0.gguf" = "89a3d462b8e945c602599a91ab2329aa387f677d88383d0e23253b9f0082e502";
          args = [
            "--spec-type draft-dflash"
            "--spec-draft-n-max 15"
            "--gpu-layers all"
            "--gpu-layers-draft all"
            "--flash-attn on"
            "--ctx-size 16384"
            "--parallel 1"
            "--temperature 0"
            "--cache-type-k q8_0"
            "--cache-type-v q8_0"
            "--top-k 1"
          ];
          ttl = 300;
          concurrencyLimit = 3;
        };
        "qwen2.5-coder-7b-fim" = {
          env = ["CUDA_VISIBLE_DEVICES=0"];
          weights = {
            repo = "ggml-org/Qwen2.5-Coder-7B-Q8_0-GGUF";
            rev = "bca77e0a8c88fc224882bcc404170c3ef17efacc";
            files."qwen2.5-coder-7b-q8_0.gguf" = "0ef48dc94a3c551a6736ac2601de38413dc9aa9318534b16e8baee08290a4aaf";
          };
          args = [
            "--gpu-layers all"
            "--split-mode none"
            "--main-gpu 0"
            "--flash-attn on"
            "--ctx-size 16384"
            "--cache-type-k q8_0"
            "--cache-type-v q8_0"
            "--cache-reuse 256"
            "--parallel 1"
            "--batch-size 2048"
            "--ubatch-size 512"
          ];
          ttl = 3600;
          concurrencyLimit = 3;
        };
        "sweep-next-edit-1.5b" = {
          weights = {
            repo = "sweepai/sweep-next-edit-1.5B";
            rev = "409016591c6c1a94f545f22328a85a3516118f34";
            files."sweep-next-edit-1.5b.q8_0.v2.gguf" = "1321ea5e5d7529e60f9770c6a0b3a965f89542d16cf4ae51bab267f6a88150da";
          };
          args = [
            "--gpu-layers all"
            "--split-mode none"
            "--main-gpu 0"
            "--flash-attn on"
            "--ctx-size 8192"
            "--parallel 1"
            "--temperature 0.1"
            "--top-k 40"
            "--cache-type-k q8_0"
            "--cache-type-v q8_0"
          ];
        };
        "sweep-next-edit-v2-7b" = {
          litellm.model_info = {
            input_cost_per_token = 0.00000002;
            mode = "completion";
            output_cost_per_token = 0.00000002;
          };
          weights = {
            repo = "henrik3/sweep-next-edit-v2-7B-GGUF";
            rev = "f88a6bc2316f6b7f9581668ae51909478d13e685";
            files."q5_k_m.gguf" = "e232581569e4584de3afdfeb06d7fba2a1298d0d3a1e4c2b513927d7a495dc46";
          };
          args = [
            "--gpu-layers all"
            "--split-mode none"
            "--flash-attn on"
            "--ctx-size 32768"
            "--parallel 4"
            "--temperature 0.1"
            "--cache-reuse 256"
            "--cache-type-k q8_0"
            "--cache-type-v q8_0"
          ];
          concurrencyLimit = 4;
        };
        "gpt-oss-20b" = {
          litellm.model_info = {
            input_cost_per_token = 0.00000018;
            mode = "chat";
            output_cost_per_token = 0.0000002;
          };
          weights = {
            repo = "unsloth/gpt-oss-20b-GGUF";
            rev = "d449b42d93e1c2c7bda5312f5c25c8fb91dfa9b4";
            files."gpt-oss-20b-F16.gguf" = "4e4f9cd88d6456e4f389e7262eca4a8d565211e2b22ece9ca7a8556168ff3c66";
          };
        };
        "qwen3-coder-30b-a3b" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
          };
          weights = {
            repo = "unsloth/Qwen3-Coder-30B-A3B-Instruct-GGUF";
            rev = "b17cb02dd882d5b6ab62fc777ad2995f19668350";
            files."Qwen3-Coder-30B-A3B-Instruct-Q4_K_M.gguf" = "fadc3e5f8d42bf7e894a785b05082e47daee4df26680389817e2093056f088ad";
          };
          args = [
            "--flash-attn on"
            "--ctx-size 262144"
            "--cache-type-k q4_0"
            "--cache-type-v q4_0"
            "--parallel 1"
            "--temperature 0.2"
            "--top-k 10"
            "--min-p 0"
            "--top-p 0.8"
            "--repeat-penalty 1.03"
          ];
          ttl = 3600;
          concurrencyLimit = 2;
        };
        "muse-glimmer-30b" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_vision = true;
          };
          weights = {
            repo = "meta-models/Muse-Glimmer-30B-GGUF";
            rev = "a0532f7263ee67f1e0a5f5c5fdcd50dd62fc9aa4";
            files."muse-glimmer-30B-kquant-17gb.gguf" = "7e9b74b7c8875e9e265695df9613bf6290f2392e479ce740495a129019c488d8";
          };
          fileArgs."--mmproj".files."mmproj-kquant.gguf" = "f48b452316f9b213758e8659444029b961a24a07f99a1abb2a9f88b06f7c00c6";
          fileArgs."--spec-draft-model".files."dflash-kquant.gguf" = "27d9a805fa29b943cfb6ad4843367cd4eaaaf06bd452d8cc3e00a2cd18a677bc";
          args = [
            "--spec-draft-n-max 10"
            "--gpu-layers all"
            "--tensor-split 1,1"
            "--ctx-size 8192"
            "--parallel 1"
            "--flash-attn on"
            "--spec-type draft-dflash"
            "--spec-draft-ngl all"
            "--temperature 0.3"
            "--top-p 0.8"
            "--top-k 40"
            "--min-p 0"
            "--n-predict 512"
            "--jinja"
          ];
          ttl = 3600;
          concurrencyLimit = 1;
        };
        "muse-glimmer-1.5-30b" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_reasoning = true;
            supports_vision = true;
          };
          server = "b13514";
          weights = {
            repo = "meta-models/Muse-Glimmer-1.5-30B-GGUF";
            rev = "916bf4e6737f6e99751310a7d4c569f21da516aa";
            files."Muse-Glimmer-1.5-30B-INT4-Q4_K.gguf" = "ded20b3bb3e98b9872a53e6e4c59b4b2e4c77d793c9559ac5c534d415addeb91";
          };
          fileArgs."--mmproj".files."mmproj-Muse-Glimmer-1.5-30B-INT4.gguf" = "7b7ccaf0d05732d42c6c41add16616086cffdf426c7c55b9460db82429da2827";
          fileArgs."--model-draft".files."dflash-Muse-Glimmer-1.5-30B-INT4-Q4_K.gguf" = "f60ab6dee1087d830cea161e8b9aa0190fe4e1dd857a78caa892aa2664f461d2";
          args = [
            "--image-max-tokens 4096"
            "--spec-type draft-dflash"
            "--spec-draft-n-max 10"
            "--n-gpu-layers 999"
            "--n-gpu-layers-draft 999"
            "--flash-attn on"
            "--ctx-size 262144"
            "--parallel 2"
            "--temp 1.0"
            "--top-p 0.95"
            "--top-k 64"
            # "--batch-size 2048"
            # "--ubatch-size 2048"
            # "--ctx-checkpoints 8"
          ];
          ttl = 900;
          concurrencyLimit = 2;
        };
        "qwen3.8-27b" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_vision = true;
          };
          weights = {
            repo = "unsloth/Qwen3.8-27B-GGUF";
            rev = "f1bfb127c64f7072bdd2cad55f258b9c8b2910fe";
            files."Qwen3.8-27B-UD-Q5_K_XL.gguf" = "176a6a3f034e9cdc447c10cd00329fc9b31002e6589b9295f2ad4f1eefe0f6ab";
          };
          fileArgs."--mmproj".files."mmproj-F16.gguf" = "cbb841a9ee0636b2ec172f5bb8df2ea8dfeb01e90fe7c6126581d662a0b4e43e";
          fileArgs."--model-draft" = {
            repo = "unsloth/Qwen3.8-27B-GGUF";
            rev = "4ca720788d1e01f1bff70c033e0d0028fd02e502";
            files."MTP/mtp-Qwen3.8-27B-Q4_0.gguf" = "50d9ce5a6da381bbcfb31061cf73df94a90e6faf8efeddee379a9cb8f1501c6e";
          };
          args = [
            "--spec-type draft-mtp"
            "--parallel 2"
            "--ctx-size 131072"
            "--cache-type-k q8_0"
            "--cache-type-v q8_0"
            "--flash-attn on"
            "--spec-draft-n-max 6"
            "--spec-draft-n-ubatch 512"
          ];
          ttl = 3600;
          concurrencyLimit = 3;
        };
        "nex-n2.5-mini" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000001;
            mode = "chat";
            output_cost_per_token = 0.0000001;
            supports_vision = true;
          };
          weights = {
            repo = "bartowski/nex-agi_Nex-N2.5-mini-GGUF";
            rev = "0048da1ad2ad33fdcf8b24bc12185cdebfe459d6";
            files."nex-agi_Nex-N2.5-mini-Q4_0.gguf" = "0fe15b40ff686e4389eeb9b193ca2dc4380e40039594d573a1335f738d72155b";
          };
          fileArgs."--mmproj".files."mmproj-nex-agi_Nex-N2.5-mini-f16.gguf" = "58ee3a02f78f1666645989f83c342e74abab32afe16d21dac4dfade659c528fb";
          args = [
            "--parallel 2"
            "--ctx-size 131072"
            "--flash-attn on"
            "--jinja"
          ];
          ttl = 3600;
          concurrencyLimit = 2;
        };
        "minicpm5-2b" = {
          litellm.model_info = {
            input_cost_per_token = 0.00000005;
            mode = "chat";
            output_cost_per_token = 0.00000005;
            supports_reasoning = true;
          };
          weights = {
            repo = "bartowski/MiniCPM5-2B-GGUF";
            rev = "31fee0334c4ed9f1e079afe586ba30cb83e0f883";
            files."MiniCPM5-2B-bf16.gguf" = "92b5df1d7e1444fa0baa925521130e367cf1267edd66904cbf0afe281765382c";
          };
          args = [
            "--parallel 1"
            "--ctx-size 65536"
            "--flash-attn on"
            "--jinja"
          ];
          ttl = 3600;
          concurrencyLimit = 2;
        };
        "minicpm5-15b-a2.5b" = {
          litellm.model_info = {
            input_cost_per_token = 0.00000005;
            mode = "chat";
            output_cost_per_token = 0.00000005;
            supports_reasoning = true;
          };
          weights = {
            repo = "openbmb/MiniCPM5-15B-A2.5B-GGUF";
            rev = "9f0e57b2c67d789c4d746ea10090653fa37886c9";
            files."MiniCPM5-15B-A2.5B-Q4_K_M.gguf" = "658e7b698a9ad0a7bd061b9a676a48c5c6acc0cf8bb98e327d6b3c8b306cf523";
          };
          args = [
            "--gpu-layers all"
            "--split-mode none"
            "--main-gpu 0"
            "--ctx-size 65536"
            "--flash-attn on"
            "--jinja"
            "--parallel 4"
            "--temp 1.0"
            "--top-p 0.95"
            "--min-p 0"
            "--no-ui"
          ];
          ttl = 3600;
          concurrencyLimit = 8;
        };
        "nex-n2.5-mini-uncensored" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000001;
            mode = "chat";
            output_cost_per_token = 0.0000001;
            supports_vision = true;
          };
          weights = {
            repo = "orcarouter/Nex-N2.5-mini-Uncensored-GGUF";
            rev = "59f36a2cd1e5c64139e271b5b406a014b68109ef";
            files."Nex-N2.5-mini-Uncensored-Q3_K_M.gguf" = "09b29439812458a2a4f0d0d61998ddd5ecba8eb49e7604793f420ee9b2cee3ec";
            gated = true;
          };
          fileArgs."--mmproj".files."mmproj-Nex-N2.5-mini-Uncensored-F16.gguf" = "4dbb59feb35bad1e510f32f3789c17f0f3d1cafe66fc4bfd73d8fcc5edb6c144";
          fileArgs."--mmproj".gated = true;
          args = [
            "--parallel 1"
            "--flash-attn on"
          ];
          ttl = 3600;
          concurrencyLimit = 1;
        };
        "qwen3-embedding-0.6b" = {
          litellm.model_info = {
            input_cost_per_token = 0.00000005;
            mode = "embedding";
            output_cost_per_token = 0.00000005;
          };
          weights = {
            repo = "Qwen/Qwen3-Embedding-0.6B-GGUF";
            rev = "370f27d7550e0def9b39c1f16d3fbaa13aa67728";
            files."Qwen3-Embedding-0.6B-f16.gguf" = "421a27e58d165478cc7acb984a688c2aa41404968b0203e7cd743ece44c54340";
          };
          args = [
            "--parallel 1"
            "--pooling last"
            "--embeddings"
            "--gpu-layers 999"
            "--ctx-size 4096"
            "--batch-size 2048"
            "--ubatch-size 2048"
          ];
        };
        "clipstral".litellm.model_info = {
          input_cost_per_token = 0.00000005;
          mode = "embedding";
          output_cost_per_token = 0.00000005;
        };
        "zeta-2.1" = {
          litellm.model_info = {
            input_cost_per_token = 0.00000002;
            mode = "completion";
            output_cost_per_token = 0.00000002;
          };
          weights = {
            repo = "mradermacher/zeta-2.1-i1-GGUF";
            rev = "92c5ffc501a76d9c92bd04c0022cebfffa461dc8";
            files."zeta-2.1.i1-Q4_K_M.gguf" = "216ddb5722a49f9ff49b21a050c4db3c801ef6f34e4bd1702d5db43e3325b076";
          };
          args = [
            "--parallel 2"
            "--spec-type ngram-mod,ngram-simple"
            "--spec-ngram-simple-size-n 12"
            "--spec-ngram-simple-size-m 16"
            "--spec-ngram-mod-n-match 24"
            "--spec-ngram-mod-n-min 8"
            "--spec-ngram-mod-n-max 16"
          ];
          concurrencyLimit = 2;
        };
        "qwen3.8-flash-next" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_vision = true;
          };
          name = "Qwen3.8 Flash Next IQ4 XS";
          weights = {
            repo = "unsloth/Qwen3.8-Flash-Next-GGUF";
            rev = "38bb39ee97821de2c9009abb7e93950eec396e66";
            files = {
              "UD-IQ4_XS/Qwen3.8-Flash-Next-UD-IQ4_XS-00001-of-00003.gguf" = "5ce89370720f8bf90890f439361282104c1aa1482d4013bb9a50923e758e71a4";
              "UD-IQ4_XS/Qwen3.8-Flash-Next-UD-IQ4_XS-00002-of-00003.gguf" = "577a38a2392b40ca2193cea502e1d92f60b8cd370675d308e0ec21885d9daaa7";
              "UD-IQ4_XS/Qwen3.8-Flash-Next-UD-IQ4_XS-00003-of-00003.gguf" = "d4634e6d84f0ebb0940be15c90d3790bf6464e3dea3a1cddc567dc0e83ad8833";
            };
          };
          fileArgs."--mmproj".files."mmproj-F16.gguf" = "1f7b7f0b984cf065c604360c29c8098362ed61b290db0ff12c6f360bb1a8a980";
          alias = null;
          fileArgs."--model-draft" = {
            repo = "unsloth/Qwen3.8-Flash-Next-GGUF";
            rev = "38bb39ee97821de2c9009abb7e93950eec396e66";
            files."MTP/mtp-Qwen3.8-Flash-Next-Q4_K_M.gguf" = "b646ef60eaae2a9ed849e75f15f399629ca22633555e99e809959e95f22a1575";
          };
          args = [
            "--split-mode layer"
            "--ctx-size 65536"
            "--parallel 1"
            "--flash-attn on"
            "--spec-type draft-mtp"
            "--spec-draft-n-max 6"
            "--spec-draft-n-ubatch 512"
            "--cache-type-k q8_0"
            "--cache-type-v q8_0"
            "--ubatch-size 256"
            "--load-mode none"
            "--jinja"
            "--cont-batching"
            "--metrics"
            "-lv 4"
          ];
          concurrencyLimit = 4;
        };
        "flint-1" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_reasoning = true;
          };
          weights = {
            repo = "ggml-org/Flint-GGUF";
            rev = "468307a1b38259e9e4c9d4fe53d4e3b76386572c";
            files."Flint-Q4_K_M.gguf" = "c3c4d93f9db92627a2fc47ea8fe8c64a094cabd3549db544bcdd2c00e9a9a347";
          };
          args = [
            "--split-mode layer"
            "--ctx-size 65536"
            "--flash-attn on"
            "--jinja"
            "--parallel 1"
            "--no-ui"
          ];
          ttl = 900;
          concurrencyLimit = 2;
        };
        "flint-1.1" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_reasoning = true;
          };
          weights = {
            repo = "ggml-org/Flint-v1.1-GGUF";
            rev = "1b02bc87634fcb7d93250afdd9f4303f7aa118c8";
            files."Flint-v1.1-Q4_K_M.gguf" = "fc382a81e3be5b848eb2d38e90037ee334ec3f7ffcaaffef2988f858ca09c637";
          };
          args = [
            "--split-mode layer"
            "--ctx-size 65536"
            "--flash-attn on"
            "--jinja"
            "--parallel 1"
            "--no-ui"
            "--temp 1.0"
            "--top-p 0.95"
            "--top-k 20"
            "--min-p 0"
          ];
          ttl = 900;
          concurrencyLimit = 2;
        };
        "clef" = {
          litellm.model_name = "clef";
          litellm.model_info = {
            mode = "decisions";
          };
          weights = {
            repo = "ggml-org/Clef-GGUF";
            rev = "415c1d23f2355fb087cfd4cdb2c04ff6422f4970";
            files."Clef-Q4_K_M.gguf" = "06a819954debafc9664ac6bf3898818185d21d7efe36d0f01009d9958bf6e1fd";
          };
          fileArgs."--mmproj".files."mmproj-Clef-Q8_0.gguf" = "744ad2db24c336fc9120dd5ba06344c0601b9efd365fe96be01ce5c4e6ab64cf";
          args = [
            "--split-mode layer"
            "--ctx-size 4096"
            "--batch-size 4096"
            "--ubatch-size 4096"
            "--flash-attn on"
            "--parallel 1"
            "--no-ui"
          ];
          ttl = 900;
          concurrencyLimit = 32;
        };
        "openjev" = {
          litellm.model_name = "openjev";
          litellm.model_info = {
            mode = "decisions";
          };
          weights = {
            repo = "ggml-org/OpenJev-GGUF";
            rev = "d2c376d11b6c466ab7bdc9fa458ace41cdf3e776";
            files."OpenJev-Q4_K_M.gguf" = "43b8d9cb89851f27c9d6bed8f073f917327bec05471da462eea77cbf896aa891";
          };
          fileArgs."--mmproj".files."mmproj-OpenJev-Q8_0.gguf" = "e372cdbf59fdd6bd2504cb64c988b31c7a42ac406a8f711df4b7a7acd9216f1e";
          args = [
            "--split-mode layer"
            "--ctx-size 16384"
            "--flash-attn on"
            "--parallel 1"
            "--no-ui"
          ];
          ttl = 900;
          concurrencyLimit = 32;
        };
        "nanbeige4.3-33b" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_reasoning = true;
          };
          weights = {
            repo = "bartowski/Nanbeige_Nanbeige4.3-33B-GGUF";
            rev = "9beb68421fdf7be095093a6888325fa2c83ddd38";
            files."Nanbeige_Nanbeige4.3-33B-Q4_K_M.gguf" = "2cef79855ca47ee6571e166db32a07089e34f3cf78e0397b262d124ddb814c37";
          };
          args = [
            "--split-mode layer"
            "--ctx-size 65536"
            "--flash-attn on"
            "--cache-type-k q8_0"
            "--cache-type-v q8_0"
            "--jinja"
            "--parallel 1"
            "--no-ui"
          ];
          ttl = 900;
          concurrencyLimit = 2;
        };
        "nanbeige4.3-3b" = {
          litellm.model_info = {
            input_cost_per_token = 0.00000005;
            mode = "chat";
            output_cost_per_token = 0.00000005;
            supports_reasoning = true;
          };
          weights = {
            repo = "Nanbeige/Nanbeige4.3-3B-GGUF";
            rev = "fe50591c889c2beeb957f0bc39a9bec23783846f";
            files."Nanbeige4.3-3B-Q6_K.gguf" = "5d89fb9600b8ffa82a5291f13b5f1f7f6a3ff38d1c6158668621fbbff4bfca1c";
          };
          args = [
            "--gpu-layers all"
            "--split-mode none"
            "--main-gpu 0"
            "--ctx-size 65536"
            "--flash-attn on"
            "--jinja"
            "--parallel 1"
            "--temp 0.6"
            "--top-p 0.95"
            "--top-k 20"
            "--no-ui"
          ];
          ttl = 3600;
          concurrencyLimit = 2;
        };
        "sage-a1.5" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_vision = true;
          };
          weights = {
            repo = "InternScience/Sage-A1.5-Q4_K_M-GGUF";
            rev = "10b179b52f2c841030db327627e707d076b4c8cf";
            files."Sage-A1.5-Q4_K_M.gguf" = "a64fe0bbf936db3eb54f66f142c2b2eee569ade83673649f549a21daef8ca395";
          };
          fileArgs."--mmproj".files."Sage-A1.5-mmproj.gguf" = "51cd4410057e8dc4152ca771a726fbfb34856f047e7049018c757d42ddd481f2";
          args = [
            "--split-mode layer"
            "--ctx-size 65536"
            "--flash-attn on"
            "--cache-type-k q4_0"
            "--cache-type-v q4_0"
            "--jinja"
            "--parallel 1"
            "--no-ui"
          ];
          ttl = 900;
          concurrencyLimit = 2;
        };
        "sage-evolve-35b" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_reasoning = true;
            supports_vision = true;
          };
          weights = {
            repo = "bartowski/Sage-Evolve-35B-GGUF";
            rev = "440032e9cbe4f65a32bf8d000e265329254ab32b";
            files."Sage-Evolve-35B-Q4_K_M.gguf" = "b416482542d4f8c6477869e5b9ed2c0647874826a33494481f81ff7cbaf0c974";
          };
          fileArgs."--mmproj".files."mmproj-Sage-Evolve-35B-f16.gguf" = "b1156c57d1ed2c9b5a9ac0e1fb61e67d7cf4e526b22bc6169bf575db0fd84303";
          args = [
            "--split-mode layer"
            "--ctx-size 262144"
            "--flash-attn on"
            "--cache-type-k q4_0"
            "--cache-type-v q4_0"
            "--jinja"
            "--temp 0.8"
            "--top-p 0.95"
            "--top-k 50"
            "--min-p 0.0"
            "--presence-penalty 0.0"
            "--repeat-penalty 1.0"
            "--parallel 1"
            "--no-ui"
          ];
          ttl = 900;
          concurrencyLimit = 2;
        };
        "unlimited-svg" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_vision = true;
          };
          server = "unlimited-svg";
          weights = {
            repo = "Xylolabs/Unlimited-SVG-GGUF";
            rev = "8c07179d6640d0fbd4c38e603d65e4a99ca2d3a2";
            files."Unlimited-SVG-Q8_0.gguf" = "a47f8708d3c2c3a1f66a028143d87d03d3a0a518e0c79516fe7ed31e66553843";
          };
          fileArgs."--mmproj".files."mmproj-Unlimited-SVG-BF16.gguf" = "b2dbddb377e0da59512e471fa47851b0da8a4e684be088a2079146b2527831d8";
          args = [
            "--ctx-size 32768"
            "--flash-attn off"
            "--jinja"
            "--parallel 1"
            "--no-ui"
            "--temp 0.5"
            "--top-p 1.0"
            "--top-k 0"
            "--min-p 0"
          ];
          ttl = 900;
          concurrencyLimit = 2;
        };
        "spark-x2.6-4b" = {
          litellm.model_info = {
            input_cost_per_token = 0.00000005;
            mode = "chat";
            output_cost_per_token = 0.00000005;
          };
          weights = {
            repo = "XHToken/Spark-X2.6-4B-GGUF";
            rev = "83b47fda018fd14f51aa63341f78266f628af5a5";
            files."Spark-X2.6-4B-Q8_0.gguf" = "145c2aa606820663f26ad530b8fc141ed885e2e9ca29f9be7c3bfe8931d58b81";
          };
          args = [
            "--gpu-layers all"
            "--split-mode none"
            "--main-gpu 0"
            "--ctx-size 65536"
            "--flash-attn on"
            "--jinja"
            "--parallel 4"
            "--no-ui"
          ];
          ttl = 3600;
          concurrencyLimit = 8;
        };
        "dr-tulu2-4b" = {
          litellm.model_info = {
            input_cost_per_token = 0.00000005;
            mode = "chat";
            output_cost_per_token = 0.00000005;
            supports_reasoning = true;
          };
          weights = {
            repo = "bartowski/allenai_DR-Tulu2-4B-GGUF";
            rev = "71847f39f71b2c9efa2eb76676c599f008e8fd22";
            files."allenai_DR-Tulu2-4B-Q8_0.gguf" = "13720f2010b4ff1f4f113a5a76d94caf8dc8e2416a816591c60f5fe71da8d97b";
          };
          args = [
            "--gpu-layers all"
            "--split-mode none"
            "--main-gpu 0"
            "--ctx-size 131072"
            "--cache-type-k q8_0"
            "--cache-type-v q8_0"
            "--flash-attn on"
            "--jinja"
            "--parallel 1"
            "--temp 1.0"
            "--top-p 0.95"
            "--top-k 20"
            "--min-p 0"
            "--presence-penalty 1.5"
            "--no-ui"
          ];
          ttl = 3600;
          concurrencyLimit = 2;
        };
        "lfm3-1.7b" = {
          litellm.model_info = {
            input_cost_per_token = 0.00000005;
            mode = "chat";
            output_cost_per_token = 0.00000005;
          };
          weights = {
            repo = "LiquidAI/LFM3-1.7B-GGUF";
            rev = "bad5729bba61d076fff20d2548e62526665af215";
            files."LFM3-1.7B-Q8_0.gguf" = "8f6b24182258205e9e01e21f1f24a1f208c1e8115578825d202ce39976af20b6";
          };
          args = [
            "--gpu-layers all"
            "--split-mode none"
            "--main-gpu 0"
            "--ctx-size 65536"
            "--flash-attn on"
            "--jinja"
            "--temp 0.1"
            "--top-k 50"
            "--repeat-penalty 1.1"
            "--parallel 4"
            "--no-ui"
          ];
          ttl = 3600;
          concurrencyLimit = 8;
        };
        "humanizer-12b" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
          };
          name = "Humanizer 12B";
          env = ["CUDA_VISIBLE_DEVICES=1"];
          weights = {
            repo = "jialinyyzz/humanizer-GGUF";
            rev = "d9c6be435fe29e6e96dc42f4c3cc185e06ae3eac";
            files."humanizer-12b-Q4_K_M.gguf" = "2229574dec5178629575ee4a153dfee7d9e924ab997d0ad9d2ac622b67e44834";
          };
          args = [
            "--gpu-layers all"
            "--split-mode none"
            "--main-gpu 0"
            "--flash-attn on"
            "--ctx-size 8192"
            "--batch-size 2048"
            "--ubatch-size 512"
            "--parallel 1"
            "--spec-type ngram-mod,ngram-simple"
            "--spec-ngram-simple-size-n 12"
            "--spec-ngram-simple-size-m 16"
            "--spec-ngram-mod-n-match 24"
            "--spec-ngram-mod-n-min 8"
            "--spec-ngram-mod-n-max 16"
            "--jinja"
            "--temp 1.0"
            "--top-p 0.95"
            "--top-k 0"
            "--min-p 0"
            "--repeat-penalty 1.0"
            "--n-predict 2048"
            "--no-ui"
          ];
          ttl = 900;
          concurrencyLimit = 2;
        };
        "arete-27b" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_vision = true;
          };
          weights = {
            repo = "bartowski/NousResearch_Arete-27B-GGUF";
            rev = "9762c8502a79bd2b8634735d75f426b9febe092c";
            files."NousResearch_Arete-27B-Q4_K_M.gguf" = "6f186a1fe0c4f741acb3a35b5df96bc2fc7279651f48500246e56079418f091b";
          };
          fileArgs."--mmproj".files."mmproj-NousResearch_Arete-27B-f16.gguf" = "0c9844f4193e2d25642dc62c5921aef23fd71855b8283cb2b2543a77934966f8";
          args = [
            "--split-mode layer"
            "--ctx-size 65536"
            "--flash-attn on"
            "--jinja"
            "--parallel 1"
            "--temp 1.0"
            "--top-p 0.95"
            "--top-k 20"
            "--min-p 0"
            "--no-ui"
          ];
          ttl = 900;
          concurrencyLimit = 2;
        };
        "inkling-2-mini" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_reasoning = true;
            supports_vision = true;
          };
          weights = {
            repo = "unsloth/Inkling-2-Mini-GGUF";
            rev = "ae9327c5fbc7333116ba32eee78bb5d2bbefae4f";
            files."Mainline_Support/Inkling-2-Mini-UD-Q4_K_XL.gguf_file" = "e64276656f072e9b2197a61723667cbdb71da66a716ffd966e572c21088f3cd3";
          };
          fileArgs."--mmproj".files."mmproj-F16.gguf" = "3bff75ffeb2d6e0371ba7bd42e30d26a7d98aea681fa44b03b5a20891cfa2c5f";
          args = [
            "--split-mode layer"
            "--ctx-size 65536"
            "--flash-attn on"
            "--jinja"
            "--parallel 1"
            "--temp 1.0"
            "--top-p 1.0"
            "--top-k 0"
            "--min-p 0"
            "--no-ui"
          ];
          ttl = 900;
          concurrencyLimit = 2;
        };
        "inkling-2-mini-gsq" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_reasoning = true;
            supports_vision = true;
          };
          weights = {
            repo = "ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF";
            rev = "f0da1097633dd7c2f5733e4077cff861be122245";
            files."Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf" = "8a3515374c3cd9b65a1677b17e805bb1e32df8e98756e5f0d2fe1837d62aa4cb";
          };
          fileArgs."--mmproj".files."mmproj-Inkling-2-Mini-BF16.gguf" = "4f8608d079a581c585b502b456630d935066e2382c53aa4b2aef0a231505b4ba";
          args = [
            "--gpu-layers all"
            "--split-mode none"
            "--main-gpu 0"
            "--ctx-size 65536"
            "--ubatch-size 128"
            "--flash-attn on"
            "--jinja"
            "--parallel 1"
            "--temp 1.0"
            "--top-p 1.0"
            "--top-k 0"
            "--min-p 0"
            "--no-ui"
          ];
          ttl = 900;
          concurrencyLimit = 2;
        };
        "inkling-2-mini-abliterated" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_reasoning = true;
          };
          weights = {
            repo = "orcarouter/Inkling-2-Mini-abliterated-GGUF";
            rev = "20b83559fef0b641145603d089210269ae721a74";
            files."Inkling-2-Mini-abliterated-Mix-12G.gguf" = "6a32c10cbd009fcbb0e727655f7418299fc03336a92cd5a2dc6d28aa9e88d7ff";
            gated = true;
          };
          args = [
            "--gpu-layers all"
            "--split-mode none"
            "--main-gpu 0"
            "--ctx-size 65536"
            "--ubatch-size 128"
            "--flash-attn on"
            "--jinja"
            "--parallel 1"
            "--temp 1.0"
            "--top-p 1.0"
            "--top-k 0"
            "--min-p 0"
            "--no-ui"
          ];
          ttl = 900;
          concurrencyLimit = 2;
        };
        "caveling-2-mini" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_reasoning = true;
            supports_vision = true;
          };
          weights = {
            repo = "caveman-so/caveling-2-mini-GSQ-RCO-GGUF";
            rev = "d1621548225e7fd32680500ac15d0c9b153a2658";
            files."Caveling-2-Mini-GSQ-RCO-IQ3_XXS.gguf" = "daa664001cb0f92a70fdf0b53e3caef3a4c2ff9c0cea741de9b31a4a5a1a2238";
          };
          fileArgs."--mmproj".files."mmproj-Caveling-2-Mini-BF16.gguf" = "66b78a259f81b793719c96deb93e2ea2bf14f14624b42ec1f4ecefd51dc22c47";
          args = [
            "--gpu-layers all"
            "--split-mode none"
            "--main-gpu 0"
            "--ctx-size 65536"
            "--ubatch-size 128"
            "--flash-attn on"
            "--jinja"
            "--parallel 1"
            "--temp 1.0"
            "--top-p 1.0"
            "--top-k 0"
            "--min-p 0"
            "--no-ui"
          ];
          ttl = 900;
          concurrencyLimit = 2;
        };
        "orcacyber-nano-1.0" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_reasoning = true;
            supports_vision = true;
          };
          weights = {
            repo = "orcarouter/OrcaCyber-Nano-1.0";
            rev = "ca34079a45aac40475cd1b1fcd3e68797f2b094f";
            files."OrcaCyber-Nano-1.0-AI-Defense-Mix-13G.gguf" = "6d383a195b96d5a77c186f9ff8b71ab2356c7ea6e0b446992244371b8c75a21b";
            gated = true;
          };
          fileArgs."--mmproj".files."mmproj-OrcaCyber-Nano-1.0-AI-Defense-F16.gguf" = "f854eb8f1e4fdd133a7375b9aa78792548e561f6d8b95da7660e91db56f85382";
          fileArgs."--mmproj".gated = true;
          args = [
            "--gpu-layers all"
            "--split-mode none"
            "--main-gpu 0"
            "--ctx-size 32768"
            "--cache-type-k q8_0"
            "--cache-type-v q8_0"
            "--flash-attn on"
            "--jinja"
            "--parallel 1"
            "--temp 1.0"
            "--top-p 0.95"
            "--top-k 20"
            "--min-p 0"
            "--no-ui"
          ];
          ttl = 900;
          concurrencyLimit = 2;
        };
        "ternary-bonsai-2.5-27b" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_reasoning = true;
            supports_vision = true;
          };
          weights = {
            repo = "prism-ml/Ternary-Bonsai-2.5-27B-GGUF";
            rev = "28a7093cc25bc151cc2b284c5570f12ce343fdcf";
            files."Ternary-Bonsai-2.5-27B-Q2_0-mtp.gguf" = "b0f83de8481c3200c529aef5fb495dbfedf2a4a3f017f7a3ea0a69c67be1d306";
          };
          fileArgs."--mmproj".files."Ternary-Bonsai-2.5-27B-mmproj-BF16.gguf" = "e287342d92332fa3577ed1d42e921dac9370c08da58ba9337fa450f6cc76cfd7";
          args = [
            "--n-gpu-layers 999"
            "--flash-attn on"
            "--spec-type draft-mtp"
            "--spec-draft-n-min 0"
            "--spec-draft-n-max 3"
            "--spec-draft-p-min 0"
            "--ctx-size 262144"
            "--parallel 2"
            "--cache-type-k q8_0"
            "--cache-type-v q8_0"
            "--jinja"
            "--temp 1.0"
            "--top-p 0.95"
            "--top-k 20"
            "--min-p 0"
            "--reasoning-budget 12288"
          ];
          ttl = 3600;
          concurrencyLimit = 3;
        };
        "nemotron-3.5-bolt-e2b" = {
          litellm.model_info = {
            input_cost_per_token = 0.00000005;
            mode = "chat";
            output_cost_per_token = 0.00000005;
            supports_reasoning = true;
          };
          weights = {
            repo = "nvidia/NVIDIA-Nemotron-3.5-Bolt-E2B-2GB";
            rev = "2d9e14bfc11f514814d65fd3c1f7126ded6cc524";
            files."Nemotron-3.5-Bolt-E2B-Q4_K_M.gguf" = "ca72b685d193c997f7a118aa00d95bf82b6ca69de7b91e540b4b602ac570c014";
          };
          args = [
            "--gpu-layers all"
            "--split-mode none"
            "--main-gpu 0"
            "--ctx-size 65536"
            "--flash-attn on"
            "--jinja"
            "--parallel 1"
            "--temp 1.0"
            "--top-p 0.95"
            "--no-ui"
          ];
          ttl = 3600;
          concurrencyLimit = 2;
        };
        "nemotron-3.5-bolt-e4b" = {
          litellm.model_info = {
            input_cost_per_token = 0.00000005;
            mode = "chat";
            output_cost_per_token = 0.00000005;
            supports_reasoning = true;
          };
          weights = {
            repo = "nvidia/NVIDIA-Nemotron-3.5-Bolt-E4B-4GB";
            rev = "f42033d1f1cbbb6c01610ee05d33644e7a611f49";
            files."Nemotron-3.5-Bolt-E4B-Q4_K_M.gguf" = "813360d24b7a366bd376f6ad479d4064d33c00568a9ca69eee514832f31f6514";
          };
          args = [
            "--gpu-layers all"
            "--split-mode none"
            "--main-gpu 0"
            "--ctx-size 65536"
            "--flash-attn on"
            "--jinja"
            "--parallel 1"
            "--temp 1.0"
            "--top-p 0.95"
            "--no-ui"
            "--reasoning-budget 24576"
            "--n-predict 32768"
          ];
          ttl = 3600;
          concurrencyLimit = 2;
        };
        "thinkingcap-gemma-4-26b-a4b" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_reasoning = true;
            supports_vision = true;
          };
          weights = {
            repo = "bottlecapai/ThinkingCap-gemma-4-26B-A4B-it-GGUF";
            rev = "bb52b322579d218a9931261d6c9cd7403d80eb96";
            files."ThinkingCap-gemma-4-26B-A4B-it-Q4_K_M.gguf" = "a8886c823fdc09694db766ba0e86eaf75e2a54ae676071ef73630868cc94c77b";
          };
          fileArgs."--mmproj".files."mmproj-ThinkingCap-gemma-4-26B-A4B-it-f16.gguf" = "4030b92de0d559d7a0cde19659761adc3d8454f06503adb8dac425acfd67c239";
          args = [
            "--split-mode layer"
            "--ctx-size 65536"
            "--flash-attn on"
            "--jinja"
            "--parallel 1"
            "--no-ui"
            "--temp 1.0"
            "--top-p 0.95"
            "--top-k 64"
          ];
          ttl = 900;
          concurrencyLimit = 2;
        };
        "gemma-4-26b-a4b" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_reasoning = true;
            supports_vision = true;
          };
          weights = {
            repo = "unsloth/gemma-4-26B-A4B-it-GGUF";
            rev = "c099eb48e663fd284577b04978a94ffccb261841";
            files."gemma-4-26B-A4B-it-UD-Q4_K_XL.gguf" = "ef728c8e0c337fd1067b947af006e38a9ef2419e56feced4fd29b4bf0636e30c";
          };
          fileArgs."--mmproj".files."mmproj-BF16.gguf" = "41926ed5f1403cf5add23b0684992805ea6f97253096132e769e65646b8cef9d";
          args = [
            "--split-mode layer"
            "--ctx-size 262144"
            "--flash-attn on"
            "--jinja"
            "--parallel 2"
            "--no-ui"
            "--temp 1.0"
            "--top-p 0.95"
            "--top-k 64"
            "--reasoning-budget 24576"
            "--n-predict 32768"
            "--repeat-penalty 1.1"
          ];
          ttl = 900;
          concurrencyLimit = 4;
        };
        "gemma-4-26b-a4b-qat" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_reasoning = true;
            supports_vision = true;
          };
          weights = {
            repo = "google/gemma-4-26B-A4B-it-qat-q4_0-gguf";
            rev = "d1c082be9cf3c8a514acf63b8761f4b41935842e";
            files."gemma-4-26B_q4_0-it.gguf" = "3eca3b8f6d7baf218a7dd6bba5fb59a56ee25fe2d567b6f5f589b4f697eca51d";
          };
          fileArgs."--mmproj".files."gemma-4-26B-it-mmproj.gguf" = "a359953a076b877db30c31dbbb4c6d93b4a6e017ee5db5784247e4d4c0dd4f3b";
          fileArgs."--model-draft" = {
            repo = "unsloth/gemma-4-26B-A4B-it-qat-GGUF";
            rev = "7b92b5b28818151e8669af2e45e88d6086f490dd";
            files."mtp-gemma-4-26B-A4B-it.gguf" = "7272d97595f0d4c74bd7b623492b7dbdaafd8b7c72f329a8270ba4eca68f768a";
          };
          args = [
            "--split-mode layer"
            "--ctx-size 262144"
            "--flash-attn on"
            "--spec-type draft-mtp"
            "--spec-draft-n-max 2"
            "--jinja"
            "--parallel 2"
            "--no-ui"
            "--temp 1.0"
            "--top-p 0.95"
            "--top-k 64"
            "--reasoning-budget 24576"
            "--n-predict 32768"
            "--repeat-penalty 1.1"
          ];
          ttl = 900;
          concurrencyLimit = 4;
        };
        "gemma-4-31b-qat" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_reasoning = true;
            supports_vision = true;
          };
          weights = {
            repo = "google/gemma-4-31B-it-qat-q4_0-gguf";
            rev = "59dde24573e7e61570dba08b18a2e1fe246955ed";
            files."gemma-4-31B_q4_0-it.gguf" = "179cfb99212709597eae5929112cfca677e1bbf566178b479ae1da0c4772874b";
          };
          fileArgs."--mmproj".files."gemma-4-31B-it-mmproj.gguf" = "6bd60bdb958548b4093196d38744b0f2290c12503a3fddd7486bffa9c5eb07a4";
          fileArgs."--model-draft" = {
            repo = "unsloth/gemma-4-31B-it-qat-GGUF";
            rev = "43cc1aeb31adf47ec06a854507ce552cd9862e6f";
            files."mtp-gemma-4-31B-it.gguf" = "3a5e99fd8d0b23afb1fccd1ee0c9ebd1f571d00399c2dae2292d217feeec0f6b";
          };
          args = [
            "--split-mode layer"
            "--ctx-size 262144"
            "--flash-attn on"
            "--spec-type draft-mtp"
            "--spec-draft-n-max 2"
            "--jinja"
            "--parallel 2"
            "--no-ui"
            "--temp 1.0"
            "--top-p 0.95"
            "--top-k 64"
            "--reasoning-budget 24576"
            "--n-predict 32768"
            "--repeat-penalty 1.1"
          ];
          ttl = 900;
          concurrencyLimit = 4;
        };
        "gemma-4-12b-qat" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_reasoning = true;
            supports_vision = true;
          };
          weights = {
            repo = "google/gemma-4-12B-it-qat-q4_0-gguf";
            rev = "29d097773436b69ff9feafd636ab4cf873786537";
            files."gemma-4-12b-it-qat-q4_0.gguf" = "93567e57a8fe10b23569b9d9ec38cd005deedf71e29477c421a4b83f418a538b";
          };
          fileArgs."--mmproj".files."mmproj-gemma-4-12b-it-qat-q4_0.gguf" = "cb018338a7538a9814d994bfe54644c71eb7ed54e31eae2f721e45fd3c260da7";
          fileArgs."--model-draft" = {
            repo = "unsloth/gemma-4-12B-it-qat-GGUF";
            rev = "980b060c40a8539ac159e0501a3e0f66a6365af3";
            files."mtp-gemma-4-12B-it.gguf" = "fcb35dea42c71333db904cee11baac525c9ef872818ee3753f6cb156f3c6f4f6";
          };
          args = [
            "--split-mode layer"
            "--ctx-size 262144"
            "--flash-attn on"
            "--spec-type draft-mtp"
            "--spec-draft-n-max 2"
            "--jinja"
            "--parallel 2"
            "--no-ui"
            "--temp 1.0"
            "--top-p 0.95"
            "--top-k 64"
            "--reasoning-budget 24576"
            "--n-predict 32768"
            "--repeat-penalty 1.1"
          ];
          ttl = 900;
          concurrencyLimit = 4;
        };
        "mistral-small-4-119b-a6b" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_reasoning = true;
            supports_vision = true;
          };
          weights = {
            repo = "unsloth/Mistral-Small-4-119B-2603-GGUF";
            rev = "bd93c721735aa32c035c0f19e738cb3371fd56ff";
            files = {
              "UD-Q4_K_XL/Mistral-Small-4-119B-2603-UD-Q4_K_XL-00001-of-00003.gguf" = "fd3cc46082e4e64eb623eea4611b02583d1de4c20a59411bf1820925d5117dfe";
              "UD-Q4_K_XL/Mistral-Small-4-119B-2603-UD-Q4_K_XL-00002-of-00003.gguf" = "f51e11020a2f36c542f3bdfda4c7e127d8d2a865e85a982e0a9185fa60d7b8f7";
              "UD-Q4_K_XL/Mistral-Small-4-119B-2603-UD-Q4_K_XL-00003-of-00003.gguf" = "9dc960d67fb1ef23029d24878b4cf6c63b743ab26cf9137402549591bd770c50";
            };
          };
          fileArgs."--mmproj".files."mmproj-BF16.gguf" = "2f1f27544c4b4074b28edb8413af92a9111d7166bbc0944fd27db56adc054d0b";
          args = [
            "--split-mode layer"
            "--ctx-size 262144"
            "--flash-attn on"
            "--jinja"
            "--temp 0.7"
            "--parallel 1"
            "--no-ui"
          ];
          ttl = 900;
          concurrencyLimit = 2;
        };
        "ministral-3-3b" = {
          litellm.model_info = {
            input_cost_per_token = 0.00000005;
            mode = "chat";
            output_cost_per_token = 0.00000005;
            supports_vision = true;
          };
          weights = {
            repo = "mistralai/Ministral-3-3B-Instruct-2512-GGUF";
            rev = "eb599d408350ea2bb60452cb86be7c7b2fc28227";
            files."Ministral-3-3B-Instruct-2512-Q4_K_M.gguf" = "9ed150d4367e68df0ac8e1540f6ddc65b42d0ee26378329d1ecbca60f93fc5f8";
          };
          fileArgs."--mmproj".files."Ministral-3-3B-Instruct-2512-BF16-mmproj.gguf" = "70ca26e41ecea9da997e2887462ad68b848fbf64da011ff4107bbe7353519ee0";
          args = [
            "--gpu-layers all"
            "--split-mode none"
            "--main-gpu 0"
            "--ctx-size 32768"
            "--flash-attn on"
            "--jinja"
            "--parallel 1"
            "--temp 0.05"
            "--no-ui"
          ];
          ttl = 3600;
          concurrencyLimit = 2;
        };
        "nemochonk-nano-95b-a7b" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_reasoning = true;
            supports_vision = true;
          };
          server = "b13514";
          weights = {
            repo = "ggml-org/NemoChonk-Nano-95B-A7B-Preview-GGUF";
            rev = "5b23cecc099385045e5a93341377e3996b42a536";
            files."NemoChonk-Nano-95B-A7B-Preview-MXFP4.gguf" = "52fdf74c8b99e85edf99ba063331668c2001119cc6b1c3d505ac723499928115";
          };
          fileArgs."--mmproj".files."mmproj-NemoChonk-Nano-95B-A7B-Preview-BF16.gguf" = "89b57b7d5c2a9b0085b7ea87cef42567d34dcf51c0918cce0d7f29bcd18fc4fd";
          args = [
            "--split-mode layer"
            "--ctx-size 65536"
            "--flash-attn on"
            "--spec-type draft-mtp"
            "--jinja"
            "--temp 1.0"
            "--top-p 1.0"
            "--min-p 0.005"
            "--parallel 1"
            "--no-ui"
            "--load-mode none"
          ];
          ttl = 900;
          concurrencyLimit = 2;
        };
        "nemotron-3.5-lightning-30b-a3b" = {
          litellm.model_info = {
            input_cost_per_token = 0.0000002;
            mode = "chat";
            output_cost_per_token = 0.0000002;
            supports_reasoning = true;
          };
          weights = {
            repo = "unsloth/NVIDIA-Nemotron-3.5-Lightning-30B-A3B-GGUF";
            rev = "f2d3fe3694501008786e81e5f20360cbf715496a";
            files."NVIDIA-Nemotron-3.5-Lightning-30B-A3B-UD-Q4_K_M.gguf" = "edcb5d4650796ed2fb412498de6f83b585862312c747ddb74f0ea04b22206181";
          };
          args = [
            "--split-mode layer"
            "--load-mode none"
            "--ctx-size 262144"
            "--flash-attn on"
            "--jinja"
            "--parallel 1"
            "--no-ui"
            "--temp 1.0"
            "--top-p 0.95"
            "--reasoning-budget 24576"
            "--n-predict 32768"
          ];
          ttl = 900;
          concurrencyLimit = 2;
        };
        "whisper-large-v3-turbo" = {
          litellm.model_info = {
            input_cost_per_second = 0.00001;
            mode = "audio_transcription";
          };
          server = "whisper";
          alias = null;
          env = ["CUDA_VISIBLE_DEVICES=1"];
          weights = {
            repo = "ggerganov/whisper.cpp";
            rev = "5359861c739e955e79d9a303bcbc70fb988958b1";
            files."ggml-large-v3-turbo-q8_0.bin" = "317eb69c11673c9de1e1f0d459b253999804ec71ac4c23c17ecf5fbe24e259a1";
          };
          args = [
            "--inference-path /v1/audio/transcriptions"
            "--convert"
            "--language auto"
          ];
          ttl = 300;
        };
        "fish-drama3".litellm.model_info = {
          input_cost_per_character = 0.00003;
          mode = "audio_speech";
        };
        "qwen3-tts".litellm.model_info = {
          input_cost_per_character = 0.000015;
          mode = "audio_speech";
        };
        "zonos3".litellm.model_info = {
          health_check_voice = "cave";
          input_cost_per_character = 0.000005;
          mode = "audio_speech";
        };
        "nemotron-3.5-bolt-e2b-mini" = {
          litellm.model_info = {
            input_cost_per_token = 0.00000005;
            mode = "chat";
            output_cost_per_token = 0.00000005;
            supports_reasoning = true;
          };
          weights = {
            repo = "nvidia/NVIDIA-Nemotron-3.5-Bolt-E2B-2GB";
            rev = "2d9e14bfc11f514814d65fd3c1f7126ded6cc524";
            files."Nemotron-3.5-Bolt-E2B-Q4_K_M.gguf" = "ca72b685d193c997f7a118aa00d95bf82b6ca69de7b91e540b4b602ac570c014";
          };
          args = [
            "--gpu-layers all"
            "--split-mode none"
            "--main-gpu 0"
            "--ctx-size 32768"
            "--flash-attn on"
            "--jinja"
            "--parallel 1"
            "--temp 1.0"
            "--top-p 0.95"
            "--no-ui"
            "--reasoning-budget 12288"
            "--n-predict 16384"
          ];
          ttl = 3600;
          concurrencyLimit = 2;
        };
        "titlegen" = {
          litellm.model_info = {
            input_cost_per_token = 0.00000005;
            mode = "chat";
            output_cost_per_token = 0.00000005;
          };
          weights = {
            repo = "unsloth/Qwen3-4B-Instruct-2507-GGUF";
            rev = "a06e946bb6b655725eafa393f4a9745d460374c9";
            files."Qwen3-4B-Instruct-2507-Q4_K_M.gguf" = "3605803b982cb64aead44f6c1b2ae36e3acdb41d8e46c8a94c6533bc4c67e597";
          };
          args = [
            "--gpu-layers all"
            "--split-mode none"
            "--main-gpu 1"
            "--ctx-size 16384"
            "--flash-attn on"
            "--jinja"
            "--temp 0.1"
            "--top-k 50"
            "--repeat-penalty 1.1"
            "--grammar-file ${./grammars/title.gbnf}"
            "--parallel 2"
            "--no-ui"
          ];
          ttl = 0;
          concurrencyLimit = 4;
        };
        "summarizer" = {
          litellm.model_info = {
            input_cost_per_token = 0.00000005;
            mode = "chat";
            output_cost_per_token = 0.00000005;
          };
          weights = {
            repo = "LiquidAI/LFM3-1.7B-GGUF";
            rev = "bad5729bba61d076fff20d2548e62526665af215";
            files."LFM3-1.7B-Q8_0.gguf" = "8f6b24182258205e9e01e21f1f24a1f208c1e8115578825d202ce39976af20b6";
          };
          args = [
            "--gpu-layers all"
            "--split-mode none"
            "--main-gpu 1"
            "--ctx-size 32768"
            "--flash-attn on"
            "--jinja"
            "--reasoning off"
            "--temp 0.3"
            "--grammar-file ${./grammars/summary.gbnf}"
            "--parallel 2"
            "--no-ui"
          ];
          ttl = 0;
          concurrencyLimit = 4;
        };
        "suggester" = {
          litellm.model_info = {
            input_cost_per_token = 0.00000005;
            mode = "chat";
            output_cost_per_token = 0.00000005;
          };
          weights = {
            repo = "unsloth/Qwen3-4B-Instruct-2507-GGUF";
            rev = "a06e946bb6b655725eafa393f4a9745d460374c9";
            files."Qwen3-4B-Instruct-2507-Q4_K_M.gguf" = "3605803b982cb64aead44f6c1b2ae36e3acdb41d8e46c8a94c6533bc4c67e597";
          };
          args = [
            "--gpu-layers all"
            "--split-mode none"
            "--main-gpu 1"
            "--ctx-size 8192"
            "--flash-attn on"
            "--jinja"
            "--temp 0.8"
            "--top-k 50"
            "--repeat-penalty 1.1"
            "--grammar-file ${./grammars/suggest.gbnf}"
            "--parallel 2"
            "--no-ui"
          ];
          ttl = 0;
          concurrencyLimit = 4;
        };
      }
      // inputs.dotfiles-private.lib.mediabusModels;
  };

  flake.nixosModules.mediabusInference = {
    self,
    config,
    lib,
    pkgs,
    ...
  }: let
    modelsDir = "/var/lib/llama-models";

    cpuFlags = [
      "GGML_SSE42"
      "GGML_AVX"
      "GGML_F16C"
      "GGML_FMA"
      "GGML_AVX2"
      "GGML_BMI2"
      "GGML_AVX512"
      "GGML_AVX512_VBMI"
      "GGML_AVX512_VNNI"
      "GGML_AVX512_BF16"
    ];

    engine = import ../engine {inherit inputs lib pkgs;} {
      inherit cpuFlags;
      flashAttnQuants = "q4_0-q4_0;q8_0-q8_0;f16-f16";
      dir = modelsDir;
    };

    served = engine mediabusModels;
    clones = import ../speech/clones.nix pkgs inputs.inference-data;
    audio = import ../speech/audiocpp.nix {
      inherit pkgs;
      source = inputs.audiocpp-src;
    };
    fish = import ../speech/fish-drama3.nix {
      inherit pkgs audio clones;
      dir = modelsDir;
    };
    qwen3Tts = import ../speech/qwen3-tts.nix {
      inherit pkgs audio clones;
      dir = modelsDir;
    };
    zonos = import ../speech/zonos3.nix {
      inherit pkgs cpuFlags clones;
      source = inputs.zonos3-src;
      dir = modelsDir;
    };
    haru = import ../speech/haru.nix {
      inherit pkgs clones;
      dir = modelsDir;
    };
    ben3 = import ../image/ben3.nix {
      inherit pkgs;
      dir = modelsDir;
    };
    mirage = import ../image/mirage.nix {
      inherit pkgs;
      inherit (ben3) python;
      dir = modelsDir;
    };
    clipstral = import ../embedding/clipstral.nix {
      inherit pkgs;
      dir = modelsDir;
    };
    fishRealtime = import ../speech/fish-realtime.nix {
      inherit pkgs;
      dir = modelsDir;
      swapPort = config.services.llama-swap.port;
      # the private-stub inference-data has no voices, then fish_duplex keeps its own
      voice = lib.mapNullable (preset: preset.fish or preset.qwen) (clones.presets.jakob or null);
    };

    modelFiles = served.files ++ [fish.file qwen3Tts.file haru.file] ++ ben3.files ++ mirage.files ++ zonos.files ++ clipstral.files ++ fishRealtime.files;
  in {
    imports = [self.nixosModules.llamaModelFetch];

    llamaModels.files = modelFiles;

    systemd.services.llama-swap.path = [config.hardware.nvidia.package.bin];

    services.llama-swap = {
      enable = true;
      package = served.llama-swap;
      listenAddress = "0.0.0.0";
      port = 11434;
      openFirewall = true;

      settings = {
        healthCheckTimeout = 300;
        logLevel = "debug";
        logToStdout = "both";
        globalTTL = 900;

        performance = {
          enable = true;
          every = "5s";
        };

        models =
          served.swap
          // {
            "fish-drama3" = fish.swap;
            "qwen3-tts" = qwen3Tts.swap;
            "haru-4b" = haru.swap;
            "ben3" = ben3.swap;
            "mirage" = mirage.swap;
            "clipstral" = clipstral.swap;
          }
          // zonos.swap
          // fishRealtime.swap;

        groups.local-gpu = {
          swap = true;
          exclusive = true;
          members =
            [
              "fish-drama3"
              "qwen3.6-35b-a3b"
              "qwen4-35b-a3b"
              "muse-glimmer-1.5-30b"
              "qwen4-35b-a3b-gsq"
              "qwen4-35b-a3b-obliterated"
              "flint-1"
              "flint-1.1"
              "clef"
              "openjev"
              "nanbeige4.3-33b"
              "nanbeige4.3-3b"
              "sage-a1.5"
              "sage-evolve-35b"
              "unlimited-svg"
              "arete-27b"
              "nex-n2.5-mini"
              "inkling-2-mini"
              "inkling-2-mini-gsq"
              "inkling-2-mini-abliterated"
              "caveling-2-mini"
              "orcacyber-nano-1.0"
              "minicpm5-15b-a2.5b"
              "nemotron-3.5-bolt-e4b"
              "nemotron-3.5-bolt-e2b"
              "nemotron-3.5-lightning-30b-a3b"
              "gemma-4-26b-a4b"
              "gemma-4-26b-a4b-qat"
              "gemma-4-31b-qat"
              "gemma-4-12b-qat"
              "mistral-small-4-119b-a6b"
              "ministral-3-3b"
              "nemochonk-nano-95b-a7b"
              "thinkingcap-gemma-4-26b-a4b"
              "haru-4b"
            ]
            ++ builtins.attrNames inputs.dotfiles-private.lib.mediabusModels;
        };

        groups.realtime-voice = {
          swap = false;
          exclusive = true;
          members = ["realtime1-mini-thinker" "s2-pro" "zonos3-mini" "realtime1-mini-atd" "fish-duplex" "fish-duplex-zonos"];
        };

        groups.mini = {
          true = false;
          exclusive = false;
          persistent = true;
          members = [
            "nemotron-3.5-bolt-e2b-mini"
          ];
        };

        groups.smol = {
          swap = false;
          exclusive = false;
          persistent = true;
          members = [
            "titlegen"
            "summarizer"
            "suggester"
          ];
        };

        groups.cpu-speech = {
          swap = false;
          exclusive = false;
          persistent = true;
          members = builtins.attrNames zonos.swap;
        };
      };
    };
  };
}
