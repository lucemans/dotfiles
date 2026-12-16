{
  "openai/gpt-6-luna" = {
    model_info = {
      base_model = "gpt-6-luna";
      mode = "chat";
      supports_reasoning = true;
    };
  };
  "openai/gpt-oss-120b" = {
    model_info = {
      base_model = "openai/gpt-oss-120b";
      mode = "chat";
      supports_reasoning = true;
    };
  };
  "z-ai/glm-5.3-flash" = {
    litellm_params = {
      provider = {
        allow_fallbacks = true;
        order = [
          "baseten"
          "z-ai"
        ];
      };
    };
    model_info = {
      base_model = "z-ai/glm-5.3-flash";
      mode = "chat";
      supports_reasoning = true;
      supports_vision = true;
    };
  };
  "openrouter/deepseek/deepseek-v4.1-flash-1214" = {
    litellm_params = {
      provider = {
        allow_fallbacks = false;
        order = [
          "deepinfra/fp8"
          "relace"
          "inference-net/fp8"
          "cloudflare"
          "together"
        ];
      };
    };
    model_info = {
      base_model = "deepseek/deepseek-v4.1-flash-1214";
      mode = "chat";
      supports_reasoning = true;
      supports_vision = true;
      max_input_tokens = 1048576;
      max_output_tokens = 131072;
    };
  };
  "openrouter/thinkingmachines/inkling-2-mini" = {
    model_info = {
      base_model = "thinkingmachines/inkling-2-mini";
      mode = "chat";
      supports_reasoning = true;
      supports_vision = true;
      max_input_tokens = 1048576;
      max_output_tokens = 943718;
    };
  };
  "openrouter/thinkingmachines/inkling-2-small" = {
    litellm_params = {
      provider = {
        allow_fallbacks = false;
        order = [
          "cerebras/fp16"
          "cloudflare"
          "deepinfra/fp8"
          "together"
        ];
      };
    };
    model_info = {
      base_model = "thinkingmachines/inkling-2-mini";
      mode = "chat";
      supports_reasoning = true;
      supports_vision = true;
      max_input_tokens = 1048576;
      max_output_tokens = 943718;
    };
  };
  "openrouter/*" = {
  };
}
