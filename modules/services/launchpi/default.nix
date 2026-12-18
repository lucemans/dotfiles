{inputs, ...}: {
  flake.nixosModules.launchpi = {config, ...}: {
    imports = [
      inputs.launchpi.nixosModules.default
    ];

    sauce = let
      launchpi = {
        owner = "launchpi";
        group = "launchpi";
        mode = "0400";
      };
    in {
      secrets = {
        "launchpi/discord-token" = launchpi;
        "launchpi/hass-token" = launchpi // {note = "A Home Assistant long-lived token.";};
      };

      templates.launchpi-missiond-admin-key =
        launchpi
        // {
          content = config.sauce.placeholder."missiond/admin-key";
        };
    };

    services.launchpi = {
      enable = true;
      host = "0.0.0.0";
      port = 7778;
      openFirewall = false;
      discovery = false;
      settings = {
        devices = [
          {
            surface_id = "network-dock-0";
            model = "Stream Deck Network Dock";
            host = "10.90.0.15";
            port = 5343;
            enable = true;
            name = "D2ND1";
          }
          {
            surface_id = "network-dock-1";
            model = "Stream Deck Network Dock";
            host = "10.90.0.234";
            port = 5343;
            enable = true;
            name = "D2ND1";
          }
          {
            surface_id = "stream-deck-studio-0";
            model = "Stream Deck Studio";
            host = "10.0.0.195";
            port = 5343;
            enable = true;
            name = "Stream Deck Studio 025912";
          }
        ];

        panels = [
          ./studio_main.toml
          ./xl_main.toml
          ./subpanel_discord.toml
          ./subpanel_mission.toml
          ./launchpad_main.toml
        ];

        plugins = {
          "discord.default" = {
            enabled = true;
            display_name = "V3X Discord";
            config = {
              user_id = "389006437613043712";
              channel_id = "855458625220378665";
              guild_id = "819404956259057714";
              max_members = 6;
              token.file = config.sauce.secrets."launchpi/discord-token".path;
            };
          };
          "hass.default" = {
            enabled = true;
            config = {
              url = "https://hass.v3x.sh";
              token.file = config.sauce.secrets."launchpi/hass-token".path;
            };
          };
          "prometheus.default" = {
            enabled = true;
            display_name = "Price Indexer";
            config = {
              target = "https://price.indexer.rs";
              path = "/metrics";
              scrape_interval_s = 60;
            };
          };
          "missiond.default" = {
            enabled = true;
            display_name = "V3X Mission";
            config = {
              url = "http://0.0.0.0:3000";
              key.file = config.sauce.templates.launchpi-missiond-admin-key.path;
            };
          };
        };
      };
    };
  };
}
