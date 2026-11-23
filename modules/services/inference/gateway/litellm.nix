{
  teapotModels,
  mediabusModels,
  ...
}: let
  inherit (import ../../../network/services.nix) services;
in {
  flake.nixosModules.litellm = {
    inputs,
    config,
    pkgs,
    lib,
    ...
  }: let
    backends = {
      v3x-t = {
        upstream = services.llamaTeapot.upstream;
        models = teapotModels;
      };
      v3x-m = {
        upstream = services.llamaMediabus.upstream;
        models = mediabusModels;
      };
    };

    localModels = lib.concatLists (lib.mapAttrsToList (prefix: backend:
      lib.mapAttrsToList (name: model: let
        metadata = model.litellm;
        decision = metadata.model_info.mode == "decisions";
      in
        metadata
        // {
          model_name = metadata.model_name or "${prefix}/${name}";
          litellm_params =
            {
              model = "${
                if decision
                then "hosted_vllm"
                else "openai"
              }/${name}";
              api_base = "http://${backend.upstream}/${
                if decision
                then "upstream/${name}"
                else "v1"
              }";
            }
            // lib.optionalAttrs (!decision) {api_key = "local";}
            // metadata.litellm_params or {};
        })
      (lib.filterAttrs (_: model: model ? litellm) backend.models))
    backends);

    openrouterModels = lib.mapAttrsToList (name: model:
      model
      // {
        model_name = name;
        litellm_params =
          {
            model = "openrouter/${lib.removePrefix "openrouter/" name}";
          }
          // model.litellm_params or {};
      })
    (import ../models/openrouter.nix);

    system = pkgs.stdenv.hostPlatform.system;
    prisma-engines = inputs.prisma-nixpkgs.legacyPackages.${system}.prisma-engines;
    prisma = inputs.prisma-nixpkgs.legacyPackages.${system}.prisma;
    litellmPkgs = inputs.nixpkgs-litellm.legacyPackages.${system}.extend (_final: prev: {
      pythonPackagesExtensions =
        prev.pythonPackagesExtensions
        ++ [
          (pythonPackages: super: {
            litellm = let
              prismaPython = super.prisma.overridePythonAttrs (old: {
                postPatch =
                  (old.postPatch or "")
                  + ''
                    substituteInPlace src/prisma/_config.py \
                      --replace-fail "default='5.17.0'" "default='5.18.0'" \
                      --replace-fail "default='393aa359c9ad4a4bb28630fb5613f9c281cde053'" "default='4c784e32044a8a016d99474bd02a3b6123742169'"
                  '';
                postInstall =
                  (old.postInstall or "")
                  + ''
                    schema="$TMPDIR/litellm-schema.prisma"
                    substitute ${super.litellm.src}/schema.prisma "$schema" \
                      --replace-fail '  provider = "prisma-client-py"' "  provider = \"prisma-client-py\"
                      output = \"$out/${pythonPackages.python.sitePackages}/prisma\""

                    export PYTHONPATH="$out/${pythonPackages.python.sitePackages}:$PYTHONPATH"
                    PATH="$out/bin:$PATH" ${lib.getExe' prisma "prisma"} generate --schema="$schema"
                  '';
                pythonImportsCheck = (old.pythonImportsCheck or []) ++ ["prisma.client"];
              });
            in
              (super.litellm.override {prisma = prismaPython;}).overridePythonAttrs (old: {
                postPatch =
                  (old.postPatch or "")
                  + ''
                    substituteInPlace litellm/main.py \
                      --replace-fail 'optional_params["instructions"] = instructions' 'optional_params["instructions"] = instructions
                        forwarded = {key: kwargs.pop(key) for key in ("voice_ref", "reference_text", "temperature") if key in kwargs}
                        if "voice_ref" in forwarded and not (isinstance(forwarded["voice_ref"], dict) and forwarded["voice_ref"].get("type") == "base64"):
                            raise litellm.BadRequestError(
                                message="voice_ref must be an object with type base64",
                                model=model,
                                llm_provider=custom_llm_provider,
                            )
                        if "temperature" in forwarded and (isinstance(forwarded["temperature"], bool) or not isinstance(forwarded["temperature"], (int, float))):
                            raise litellm.BadRequestError(
                                message="temperature must be a number",
                                model=model,
                                llm_provider=custom_llm_provider,
                            )
                        if forwarded:
                            optional_params["extra_body"] = forwarded'
                    substituteInPlace litellm/proxy/_types.py \
                      --replace-fail '"/v1/audio/speech",' '"/v1/audio/speech",
                            "/v1/audio/voices",'
                    substituteInPlace litellm/proxy/proxy_server.py \
                      --replace-fail 'async def _audio_speech_chunk_generator(' '@router.get("/v1/audio/voices", dependencies=[Depends(user_api_key_auth)], tags=["audio"])
                    async def audio_voices(model: str, user_api_key_dict: UserAPIKeyAuth = Depends(user_api_key_auth)):
                        if model in (user_api_key_dict.aliases or {}) or model in (user_api_key_dict.team_model_aliases or {}):
                            raise HTTPException(status_code=400, detail=f"{model} is a model alias")
                        await can_key_call_resolved_model(model=model, llm_model_list=llm_model_list, valid_token=user_api_key_dict, llm_router=llm_router)
                        deployments = llm_router.get_model_list(model_name=model, team_id=user_api_key_dict.team_id) if llm_router else None
                        if not deployments:
                            raise HTTPException(status_code=404, detail=f"Unknown model {model}")
                        deployment = deployments[0]
                        if deployment.get("model_info", {}).get("mode") != "audio_speech":
                            raise HTTPException(status_code=400, detail=f"{model} is not a speech model")
                        params = deployment["litellm_params"]
                        response = await litellm.module_level_aclient.get(
                            params["api_base"] + "/audio/voices",
                            params={"model": params["model"].split("/", 1)[1]},
                            headers={"Authorization": "Bearer " + params["api_key"]},
                            timeout=300,
                        )
                        if response.status_code != 200:
                            raise HTTPException(status_code=502, detail=f"Upstream answered {response.status_code}")
                        return response.json()


                    async def _audio_speech_chunk_generator('
                  '';
                makeWrapperArgs =
                  (old.makeWrapperArgs or [])
                  ++ [
                    "--prefix"
                    "PATH"
                    ":"
                    (lib.makeBinPath [prisma])
                  ];
                pythonImportsCheck =
                  (old.pythonImportsCheck or [])
                  ++ [
                    "litellm_proxy_extras"
                    "litellm.proxy._experimental.mcp_server.outbound_credentials.types"
                    "prisma.client"
                  ];
              });
          })
        ];
    });
  in {
    sops.secrets.teapot_litellm_master_key = {
      mode = "0400";
    };
    sops.secrets.teapot_litellm_salt_key = {
      mode = "0400";
    };
    sops.secrets.teapot_litellm_openrouter_key = {
      mode = "0400";
    };
    sops.secrets.teapot_litellm_zeroparams_key = {
      mode = "0400";
    };

    sops.templates.teapot_litellm_env = {
      mode = "0400";
      content = ''
        LITELLM_MASTER_KEY=${config.sops.placeholder.teapot_litellm_master_key}
        LITELLM_SALT_KEY=${config.sops.placeholder.teapot_litellm_salt_key}
        OPENROUTER_API_KEY=${config.sops.placeholder.teapot_litellm_openrouter_key}
        ZEROPARAMS_API_KEY=${config.sops.placeholder.teapot_litellm_zeroparams_key}
        DATABASE_URL=postgresql://litellm@127.0.0.1/litellm
      '';
    };

    sauce.templates.teapot_litellm_oauth2_env.content = ''
      GENERIC_CLIENT_SECRET=${config.sauce.placeholder."sso/litellm"}
    '';

    services.postgresql = {
      enable = true;
      authentication = ''
        host litellm litellm 127.0.0.1/32 trust
      '';
      ensureDatabases = ["litellm"];
      ensureUsers = [
        {
          name = "litellm";
          ensureDBOwnership = true;
        }
      ];
    };

    services.litellm = {
      enable = true;
      package = litellmPkgs.litellm;
      host = config.v3x.address;
      port = 4000;
      environmentFile = config.sops.templates.teapot_litellm_env.path;
      environment = {
        HOME = "/var/lib/litellm";
        PRISMA_QUERY_ENGINE_BINARY = lib.getExe' prisma-engines "query-engine";
        PRISMA_SCHEMA_ENGINE_BINARY = lib.getExe' prisma-engines "schema-engine";
        PROXY_BASE_URL = "https://${services.inference.name}";
        GENERIC_CLIENT_ID = "litellm";
        GENERIC_AUTHORIZATION_ENDPOINT = "https://${services.auth.name}/ui/oauth2";
        GENERIC_TOKEN_ENDPOINT = "https://${services.auth.name}/oauth2/token";
        GENERIC_USERINFO_ENDPOINT = "https://${services.auth.name}/oauth2/openid/litellm/userinfo";
        GENERIC_CLIENT_USE_PKCE = "true";
      };
      settings = {
        general_settings = {
          master_key = "os.environ/LITELLM_MASTER_KEY";
          database_url = "os.environ/DATABASE_URL";
        };
        model_list = let
          inAccessGroup = group: model: lib.recursiveUpdate model {model_info.access_groups = [group];};
          selfHosted =
            localModels
            ++ [
              {
                litellm_params = {
                  api_base = "http://127.0.0.1:8083/v1";
                  api_key = "local";
                  model = "openai/piper";
                };
                model_info = {
                  health_check_voice = "glados-original";
                  input_cost_per_character = 0.000001;
                  mode = "audio_speech";
                };
                model_name = "v3x-t/piper";
              }
              {
                litellm_params = {
                  api_base = "http://${services.llamaMediabus.upstream}/v1";
                  api_key = "local";
                  model = "openai/fish-drama3";
                };
                model_info = {
                  input_cost_per_character = 0.00003;
                  mode = "audio_speech";
                };
                model_name = "v3x-m/fish-drama3";
              }
              {
                litellm_params = {
                  api_base = "http://${services.llamaMediabus.upstream}/v1";
                  api_key = "local";
                  model = "openai/qwen3-tts";
                };
                model_info = {
                  input_cost_per_character = 0.000015;
                  mode = "audio_speech";
                };
                model_name = "v3x-m/qwen3-tts";
              }
              {
                litellm_params = {
                  api_base = "http://${services.llamaMediabus.upstream}/v1";
                  api_key = "local";
                  model = "openai/zonos3";
                };
                model_info = {
                  health_check_voice = "cave";
                  input_cost_per_character = 0.000005;
                  mode = "audio_speech";
                };
                model_name = "v3x-m/zonos3";
              }
              {
                litellm_params = {
                  api_base = "http://${services.llamaMediabus.upstream}/v1";
                  api_key = "local";
                  model = "openai/whisper-large-v3-turbo";
                };
                model_info = {
                  input_cost_per_second = 0.00001;
                  mode = "audio_transcription";
                };
                model_name = "v3x-m/whisper-large-v3-turbo";
              }
            ];
          models =
            map (model:
              inAccessGroup (
                if lib.hasPrefix "audio_" model.model_info.mode
                then "speech"
                else "local"
              )
              model)
            selfHosted
            ++ [
              (inAccessGroup "zeroparams" {
                litellm_params = {
                  api_base = "https://zeroparams.itdata.nu/v1";
                  api_key = "os.environ/ZEROPARAMS_API_KEY";
                  model = "openai/jonatan";
                };
                model_info = {
                  mode = "chat";
                };
                model_name = "zeroparams/jonatan";
              })
            ]
            ++ map (inAccessGroup "openrouter") openrouterModels;
          names = map (model: model.model_name) models;
        in
          assert lib.assertMsg (lib.length names == lib.length (lib.unique names)) "LiteLLM public model names must be unique"; models;
        router_settings = {
          routing_strategy = "simple-shuffle";
          num_retries = 1;
        };
      };
    };

    systemd.services.litellm = {
      requires = ["postgresql.service"];
      after = ["postgresql.service" "wireguard-wg0.service"];
      wants = ["wireguard-wg0.service"];
      path = [pkgs.openssl];
      serviceConfig.EnvironmentFile = [config.sauce.templates.teapot_litellm_oauth2_env.path];
    };
  };
}
