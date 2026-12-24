{inputs, ...}: let
  inherit (import ../../../network/services.nix) services;
in {
  flake.nixosModules.missionDisplay = {
    config,
    pkgs,
    ...
  }: {
    imports = [inputs.missiond.nixosModules.default];

    sauce.read = ["kettle-butler/calendar-token"];

    sauce.secrets = let
      luc = {
        owner = "luc";
        mode = "0400";
      };
      generated =
        luc
        // {
          generator = {
            encoding = "base64url";
            min = 64;
            max = 128;
          };
        };
    in {
      "missiond/admin-key" = generated;
      "missiond/webhook-doorbell-token" = generated;
      "missiond/rtsp-front-door" = luc;
      "missiond/ics-ef" = luc;
      "missiond/ics-ef-protocol" = luc;
      "missiond/ics-v3x" = luc;
      "missiond/ics-personal" = luc;
    };

    sauce.templates.missiond-ics-butler = {
      owner = "luc";
      content = "https://${services.butler.name}/calendar/${config.sauce.placeholder."kettle-butler/calendar-token"}/events.ics";
    };

    services.missiond = {
      enable = true;
      user = "luc";
      host = "0.0.0.0";
      openFirewall = false;
      adminKeyFile = config.sauce.secrets."missiond/admin-key".path;

      extraPackages = [
        config.programs.niri.package
        pkgs.ddcutil
        pkgs.grim
        pkgs.mpv
      ];

      settings = {
        device_id = "v3x-mission";

        chromium.binary_path = "${pkgs.chromium}/bin/chromium";

        display = {
          output = "DP-1";
          schedule = [
            {
              days = ["mon" "tue" "wed" "thu" "fri" "sat" "sun"];
              from = "09:00";
              to = "03:00";
            }
          ];
        };

        tabs = {
          grafana-overview = {
            name = "Overview";
            url = "http://127.0.0.1:3001/d/mission-overview/?kiosk&autofitpanels";
          };
          homelab-uptime = {
            name = "Uptime";
            url = "http://127.0.0.1:3001/d/homelab-uptime/?kiosk&autofitpanels";
          };
          indexer-prices = {
            name = "Prices";
            url = "http://127.0.0.1:3001/d/indexer-prices/?kiosk&autofitpanels";
          };
          storage = {
            name = "Storage";
            url = "http://127.0.0.1:3001/d/storage/?kiosk&autofitpanels";
          };
          usage = {
            name = "Usage";
            url = "http://127.0.0.1:3001/d/metered-usage/?kiosk&autofitpanels";
          };

          front-door = {
            rtsp.file = config.sauce.secrets."missiond/rtsp-front-door".path;
            stinger = "doorbell";
          };
        };

        meetings.providers = {
          "jitsi" = ["eu.meet.ethereum.org"];
        };

        notifications = {
          stingers.doorbell = {
            file = "doorbell.webm";
            max_duration = "2500ms";
          };

          webhooks.doorbell = {
            token.file = config.sauce.secrets."missiond/webhook-doorbell-token".path;
            title = "Someone is at the door";
            level = "warning";
            mode = "takeover";
            tab_id = "front-door";
            stinger = "doorbell";
            duration = "30s";
          };
        };

        media = {
          "doorbell.webm" = "/home/luc/doorbell.webm";
        };

        calendars = {
          ef = {
            name = "EF";
            url.file = config.sauce.secrets."missiond/ics-ef".path;
            window = "12h";
            leads = ["5m" "0s"];
          };
          ef_protocol = {
            name = "EF Protocol";
            url.file = config.sauce.secrets."missiond/ics-ef-protocol".path;
            window = "12h";
            leads = ["5m" "0s"];
          };
          v3x = {
            name = "V3X";
            url.file = config.sauce.secrets."missiond/ics-v3x".path;
            window = "12h";
            leads = ["5m" "0s"];
          };
          personal = {
            name = "Personal";
            url.file = config.sauce.secrets."missiond/ics-personal".path;
            window = "12h";
            leads = ["5m" "0s"];
          };
          butler = {
            name = "Butler";
            url.file = config.sauce.templates.missiond-ics-butler.path;
            window = "12h";
            leads = ["5m" "0s"];
          };
        };
        calendarDefaults.poll = "5m";

        playlists.mission-display = {
          name = "Mission Display";
          interval = "1m";
          hold = "5m";
          is_default = true;
          tabs = ["grafana-overview" "homelab-uptime" "indexer-prices" "storage" "usage"];
        };
      };
    };
  };
}
