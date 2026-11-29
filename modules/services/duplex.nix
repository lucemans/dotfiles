{inputs, ...}: let
  inherit (import ../network/hosts.nix) hosts;
  inherit (import ../network/topology.nix) hub;
in {
  flake.nixosModules.duplex = {config, ...}: {
    imports = [inputs.duplex.nixosModules.default];

    sauce.secrets = {
      "duplex/server-key" = {
        once = {
          encoding = "raw";
          bytes = 32;
        };
        note = "encryption key";
      };
      "duplex/telegram-app" = {
        note = "api_id & api_hash";
        restartUnits = ["duplex-server.service"];
      };
    };

    v3x.backup.paths = ["/var/lib/duplex-server"];

    services.duplex-server = {
      enable = true;
      listen = "${config.v3x.address}:8472";
      trustedProxies = [hosts.${hub}.address];
      serverKeyFile = config.sauce.secrets."duplex/server-key".path;
      telegram.appFile = config.sauce.secrets."duplex/telegram-app".path;
      alsoOffer = ["signal" "whatsapp"];
    };

    systemd.services.duplex-server = {
      after = ["wireguard-wg0.service"];
      wants = ["wireguard-wg0.service"];
      unitConfig.RequiresMountsFor = ["/var/lib/duplex-server"];
    };
  };

  flake.nixosModules.duplexClient = {pkgs, ...}: {
    users.users.luc.packages = [inputs.duplex.packages.${pkgs.stdenv.hostPlatform.system}.duplex];
  };
}
