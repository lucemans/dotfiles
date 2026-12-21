{inputs, ...}: let
  inherit (import ../network/services.nix) services;
in {
  flake.nixosModules.kettleButler = {
    config,
    lib,
    pkgs,
    ...
  }: {
    imports = [inputs.kettle-butler.nixosModules.default];

    sauce = let
      feeds = map (feed: "missiond/ics-${feed.name}") config.services.kettle-butler.integrations.caldav.subscriptions;
    in {
      read = ["sso/kettle-butler"] ++ feeds;

      secrets =
        {
          "kettle-butler/store-key".once = {
            encoding = "alphanum";
            min = 40;
            max = 64;
          };
          "kettle-butler/calendar-token" = {
            once = {
              encoding = "alphanum";
              min = 40;
              max = 64;
            };
            note = "The token in https://${services.butler.name}/calendar/<token>/events.ics, the read-only feed of the butler calendar.";
            restartUnits = ["kettle-butler.service"];
          };
          "kettle-butler/voice-hook-key" = {
            once = {
              encoding = "hex";
              bytes = 32;
            };
            note = "The signing secret the Pebble Index 01 app uses for https://${services.butler.name}/hooks/voice.";
            restartUnits = ["kettle-butler.service"];
          };
          "kettle-butler/ingestarr-token" = {
            note = "An ingestarr api token, made on the API tokens page of ${services.ingestarr.name}.";
            restartUnits = ["kettle-butler.service"];
          };
          "kettle-butler/hass-token" = {
            note = "Long-lived access token to Home Assistant";
            restartUnits = ["kettle-butler.service"];
          };
          "kettle-butler/inference-token" = {
            note = "LiteLLM key that Luc makes for kettle-butler on ${services.inference.name}";
            restartUnits = ["kettle-butler.service"];
          };
          "kettle-butler/dhl-email" = {
            note = "DHL Account Email (Tracking)";
            restartUnits = ["kettle-butler.service"];
          };
          "kettle-butler/dhl-password" = {
            note = "DHL Account Password (Tracking)";
            restartUnits = ["kettle-butler.service"];
          };
          "kettle-butler/dpd-email" = {
            note = "DPD Account Email (Tracking)";
            restartUnits = ["kettle-butler.service"];
          };
          "kettle-butler/dpd-password" = {
            note = "DPD Account Password (Tracking)";
            restartUnits = ["kettle-butler.service"];
          };
          "sso/kettle-butler".restartUnits = ["kettle-butler.service"];
        }
        // lib.genAttrs feeds (_: {restartUnits = ["kettle-butler.service"];});
    };

    v3x.backup.paths = ["/var/lib/private/kettle-butler"];

    services.kettle-butler = {
      enable = true;

      browser = "${pkgs.playwright-driver.browsers-chromium}/chromium-${pkgs.playwright-driver.browsersJSON.chromium.revision}/chrome-linux64/chrome";

      settings = {
        daemon = {
          bind = "${config.v3x.address}:3300";
          allowed_hosts = [services.butler.name];
        };

        auth.oidc = {
          issuer = "https://${services.auth.name}/oauth2/openid/kettle-butler";
          client_id = "kettle-butler";
          base_url = "https://${services.butler.name}";
          allowed_groups = ["kettle_butler_users@${services.auth.name}"];
        };

        inference = {
          backends.v3x-m.url = "https://${services.inference.name}";
          backends.v3x-t.url = "https://${services.inference.name}";
          roles.main = {
            backend = "v3x-m";
            model = "v3x-m/muse-glimmer-1.5-30b";
            context = 131072;
            images = true;
          };
          roles.small = {
            backend = "v3x-m";
            model = "v3x-m/nemotron-3.5-bolt-e2b-mini";
            context = 32768;
          };
          roles.stt = {
            backend = "v3x-m";
            model = "v3x-m/whisper-large-v3-turbo";
          };
          roles.embed = {
            backend = "v3x-m";
            model = "v3x-t/embeddinggemma-2";
          };
          roles.decision = {
            backend = "v3x-t";
            model = "v3x-t/d1-2b";
          };
          roles.title = {
            backend = "v3x-t";
            model = "v3x-t/titlegen";
          };
          models = {
            lightning = {
              backend = "v3x-m";
              model = "v3x-m/nemotron-3.5-lightning-30b-a3b";
              context = 65536;
            };
            qwen4 = {
              backend = "v3x-m";
              model = "v3x-m/qwen4-35b-a3b";
              context = 262144;
              images = true;
            };
            bolt-e4b = {
              backend = "v3x-m";
              model = "v3x-m/nemotron-3.5-bolt-e4b";
              context = 65536;
            };
            gemma-4-26b-a4b = {
              backend = "v3x-m";
              model = "v3x-m/gemma-4-26b-a4b";
              context = 131072;
              images = true;
            };
          };
        };

        hooks.voice = {
          adapter = "voice";
          secret_file = "/run/credentials/kettle-butler.service/voice-hook-key";
        };
      };

      secrets = {
        store-key = config.sauce.secrets."kettle-butler/store-key".path;
        calendar-token = config.sauce.secrets."kettle-butler/calendar-token".path;
        oidc-client-secret = config.sauce.secrets."sso/kettle-butler".path;
        inference-v3x-t = config.sauce.secrets."kettle-butler/inference-token".path;
        inference-v3x-m = config.sauce.secrets."kettle-butler/inference-token".path;
        voice-hook-key = config.sauce.secrets."kettle-butler/voice-hook-key".path;
      };

      integrations = {
        ingestarr = {
          enable = true;
          url = "http://${config.services.ingestarr.host}:${toString config.services.ingestarr.port}";
          tokenFile = config.sauce.secrets."kettle-butler/ingestarr-token".path;
        };

        hass = {
          enable = true;
          url = "https://${services.home.name}";
          tokenFile = config.sauce.secrets."kettle-butler/hass-token".path;
          allow.domains = ["sensor" "binary_sensor" "climate" "light" "switch" "person" "weather" "assist_satellite"];
          write.domains = ["light" "assist_satellite" "media_player"];
        };

        caldav = let
          calendars = ["ef" "ef-protocol" "v3x" "personal"];
        in {
          enable = true;
          subscriptions =
            map (name: {
              inherit name;
              urlFile = config.sauce.secrets."missiond/ics-${name}".path;
            })
            calendars;
        };
        searxng = {
          enable = true;
          url = "http://${services.search.upstream}";
        };
        dhl = {
          enable = true;
          emailFile = config.sauce.secrets."kettle-butler/dhl-email".path;
          passwordFile = config.sauce.secrets."kettle-butler/dhl-password".path;
        };
        dpd = {
          enable = true;
          emailFile = config.sauce.secrets."kettle-butler/dpd-email".path;
          passwordFile = config.sauce.secrets."kettle-butler/dpd-password".path;
        };
        gls.enable = true;
        ups.enable = true;
        postnl.enable = true;
      };
    };

    systemd.services.kettle-butler = {
      after = ["wireguard-wg0.service"];
      wants = ["wireguard-wg0.service"];
      unitConfig.RequiresMountsFor = ["/var/lib/private/kettle-butler"];
    };
  };
}
