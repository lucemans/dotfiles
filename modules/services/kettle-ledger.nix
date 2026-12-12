{inputs, ...}: let
  inherit (import ../network/services.nix) services;
  inherit (import ../network/hosts.nix) hosts;
  inherit (import ../network/topology.nix) hub;
in {
  flake.nixosModules.kettleLedger = {
    config,
    pkgs,
    ...
  }: {
    imports = [inputs.kettle-ledger.nixosModules.default];

    v3x.backup.paths = ["/var/lib/private/kettle-ledger"];

    sauce = {
      read = ["sso/kettle-ledger"];

      secrets = {
        "sso/kettle-ledger".restartUnits = ["kettle-ledger.service"];
        "kettle-ledger/paperless-url" = {
          note = "Paperless URL";
          restartUnits = ["kettle-ledger.service"];
        };
        "kettle-ledger/paperless-token" = {
          note = "Paperless Token";
          restartUnits = ["kettle-ledger.service"];
        };
        # "kettle-ledger/blockscout-api-key" = {
        #   note = "Blockscout API Key";
        #   restartUnits = ["kettle-ledger.service"];
        # };
        "kettle-ledger/rpc-url" = {
          note = "RPC Url";
          restartUnits = ["kettle-ledger.service"];
        };
      };
      templates.kettle-ledger-env = {
        mode = "0400";
        # EXPLORER_API_KEY=${config.sauce.placeholder."kettle-ledger/blockscout-api-key"}
        content = ''
          PAPERLESS_URL=${config.sauce.placeholder."kettle-ledger/paperless-url"}
          RPC_URL=${config.sauce.placeholder."kettle-ledger/rpc-url"}
        '';
      };
    };

    services.kettle-ledger = {
      enable = true;
      bind = "${config.v3x.address}:3400";
      baseCurrency = "EUR";
      environmentFile = config.sauce.templates.kettle-ledger-env.path;
      publicUrl = "https://${services.ledger.name}";

      auth.oidc = {
        issuer = "https://${services.auth.name}/oauth2/openid/kettle-ledger";
        # client_id = "kettle-ledger";
        # base_url = "https://${services.ledger.name}";
        clientSecretFile = config.sauce.secrets."sso/kettle-ledger".path;
        allowedGroups = ["kettle_ledger_users@${services.auth.name}"];
      };
    };

    systemd.services.kettle-ledger = {
      after = ["wireguard-wg0.service"];
      wants = ["wireguard-wg0.service"];
      unitConfig.RequiresMountsFor = ["/var/lib/private/kettle-ledger"];
      environment.PAPERLESS_TOKEN_FILE = "/run/credentials/kettle-ledger.service/paperless-token";
      serviceConfig = {
        LoadCredential = ["paperless-token:${config.sauce.secrets."kettle-ledger/paperless-token".path}"];
        BindReadOnlyPaths = [
          "${pkgs.writeText "kettle-ledger-hosts" ''
            127.0.0.1 localhost
            ::1 localhost
            10.90.0.10 books.v3x.sh
            ${hosts.${hub}.address} ${services.auth.name}
          ''}:/etc/hosts"
        ];
        InaccessiblePaths = ["/run/nscd"];
      };
    };
  };
}
