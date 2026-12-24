{inputs, ...}: let
  inherit (import ../../../network/topology.nix) hub;
  inherit (import ../../../network/hosts.nix) hosts;
in {
  flake.nixosModules.missiondosDisplay = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.services.missiond;

    output = "HDMI-A-1";
    powerOn = ["wlr-randr" "--output" output "--on" "--transform" "270"];

    helloPage = pkgs.writeText "hello.html" ''
      <!doctype html>
      <html lang="en">
        <meta charset="utf-8">
        <title>missiondos</title>
        <style>
          body {
            margin: 0;
            height: 100vh;
            display: grid;
            place-items: center;
            background: #000;
            color: #fff;
            font: 12vw sans-serif;
          }
        </style>
        <body>hello</body>
      </html>
    '';
  in {
    imports = [inputs.missiond.nixosModules.default];

    services.missiond = {
      enable = true;
      user = "luc";
      host = "0.0.0.0";
      openFirewall = false;
      adminKeyFile = "/var/lib/missiond/admin-key";

      extraPackages = [
        pkgs.ddcutil
        pkgs.grim
        pkgs.wlr-randr
      ];

      settings = {
        device_id = "v3x-missiondos";

        chromium = {
          binary_path = "${pkgs.chromium}/bin/chromium";
          extra_args = ["kiosk"];
        };

        display = {
          power_on = powerOn;
          power_off = ["wlr-randr" "--output" output "--off"];
          schedule = [
            {
              days = ["mon" "tue" "wed" "thu" "fri" "sat" "sun"];
              from = "09:00";
              to = "03:00";
            }
          ];
        };

        tabs.hello = {
          name = "Hello";
          url = "file://${helloPage}";
        };

        playlists.missiondos = {
          interval = "1m";
          is_default = true;
          tabs = ["hello"];
        };
      };
    };

    systemd.services.missiond-admin-key = {
      requiredBy = ["cage-tty1.service"];
      before = ["cage-tty1.service"];
      unitConfig.ConditionFileNotEmpty = "!${cfg.adminKeyFile}";
      serviceConfig = {
        Type = "oneshot";
        User = cfg.user;
        StateDirectory = "missiond";
        UMask = "0077";
      };
      script = ''
        ${lib.getExe pkgs.openssl} rand -hex 32 > ${cfg.adminKeyFile}.new
        mv ${cfg.adminKeyFile}.new ${cfg.adminKeyFile}
      '';
    };

    services.cage = {
      enable = true;
      inherit (cfg) user;
      program = pkgs.writeShellScript "missiondos-session" ''
        ${lib.escapeShellArgs powerOn}
        exec ${lib.getExe cfg.package}
      '';
      environment = {
        WLR_LIBINPUT_NO_DEVICES = "1";
        inherit
          (config.systemd.user.services.missiond.environment)
          MISSIOND_CONFIG_DIR
          MISSIOND_CONFIG_READ_ONLY
          MISSIOND_STATE_DIR
          MISSIOND_CACHE_DIR
          ;
      };
      restartIfChanged = true;
    };
    systemd.services.cage-tty1 = {
      path = cfg.extraPackages;
      serviceConfig = {
        Restart = "always";
        StateDirectory = "missiond";
        CacheDirectory = "missiond";
      };
    };

    fonts.enableDefaultPackages = true;
    hardware.i2c.enable = true;

    networking.firewall.extraCommands = ''
      iptables -I nixos-fw 1 -i wg0 -s ${hosts.${hub}.address} -p tcp --dport ${toString cfg.port} -j ACCEPT
      iptables -I nixos-fw 2 -i wg0 -p tcp --dport ${toString cfg.port} -j DROP
    '';
  };
}
