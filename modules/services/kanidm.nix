_: let
  inherit (import ../network/topology.nix) zone;
  inherit (import ../network/services.nix) services;
in {
  flake.nixosModules.kanidm = {
    config,
    lib,
    pkgs,
    ...
  }: let
    certificates = config.security.acme.certs.${zone}.directory;
  in {
    services.kanidm = {
      package = pkgs.kanidmWithSecretProvisioning_1_11;

      server = {
        enable = true;
        settings = {
          bindaddress = "${config.v3x.address}:8443";
          domain = services.auth.name;
          origin = "https://${services.auth.name}";
          tls_chain = "${certificates}/fullchain.pem";
          tls_key = "${certificates}/key.pem";
        };
      };

      client = {
        enable = true;
        settings.uri = "https://${services.auth.name}";
      };

      provision = {
        enable = true;

        instanceUrl = "https://${services.auth.name}:8443";
        idmAdminPasswordFile = config.sauce.secrets."kanidm/idm-admin-password".path;

        groups.librechat_users = {};
        groups.freshrss_users = {};
        groups.kettle_butler_users = {};
        groups.kettle_ledger_users = {};
        extraJsonFile = config.sauce.secrets."kanidm/people".path;

        groups.f0 = {};
        groups.f1 = {};
        groups.f2 = {};
        groups.librechat_users.members = services.chat.access;
        groups.freshrss_users.members = services.rss.access;
        groups.litellm_users.members = services.inference.access;
        groups.kettle_forge_users.members = services.forge.access;
        groups.ingestarr_users.members = services.ingestarr.access;

        persons.luc = {
          displayName = "Luc";
          mailAddresses = ["luc@v3x.email"];
          groups = ["librechat_users" "freshrss_users" "litellm_users" "kettle_forge_users" "ingestarr_users" "kettle_butler_users" "kettle_ledger_users"];
        };

        systems.oauth2.librechat = {
          displayName = services.chat.title;
          originUrl = "https://${services.chat.name}/oauth/openid/callback";
          originLanding = "https://${services.chat.name}";
          basicSecretFile = config.sauce.secrets."sso/librechat".path;
          preferShortUsername = true;
          scopeMaps.librechat_users = ["openid" "profile" "email"];
        };

        systems.oauth2.litellm = {
          displayName = services.inference.title;
          originUrl = "https://${services.inference.name}/sso/callback";
          originLanding = "https://${services.inference.name}";
          basicSecretFile = config.sauce.secrets."sso/litellm".path;
          preferShortUsername = true;
          scopeMaps.litellm_users = ["openid" "profile" "email"];
        };

        systems.oauth2.freshrss = {
          displayName = services.rss.title;
          originUrl = "https://${services.rss.name}/i/oidc/";
          originLanding = "https://${services.rss.name}";
          basicSecretFile = config.sauce.secrets."sso/freshrss".path;
          preferShortUsername = true;
          scopeMaps.freshrss_users = ["openid" "profile" "email"];
        };

        systems.oauth2.kettle-forge = {
          displayName = services.forge.title;
          originUrl = "https://${services.forge.name}/auth/callback";
          originLanding = "https://${services.forge.name}";
          basicSecretFile = config.sauce.secrets."sso/kettle-forge".path;
          preferShortUsername = true;
          scopeMaps.kettle_forge_users = ["openid" "profile" "email" "groups"];
        };

        systems.oauth2.ingestarr = {
          displayName = services.ingestarr.title;
          originUrl = "https://${services.ingestarr.name}/auth/callback";
          originLanding = "https://${services.ingestarr.name}";
          basicSecretFile = config.sauce.secrets."sso/ingestarr".path;
          preferShortUsername = true;
          scopeMaps.ingestarr_users = ["openid" "profile" "groups"];
        };

        systems.oauth2.kettle-butler = {
          displayName = services.butler.title;
          originUrl = "https://${services.butler.name}/auth/callback";
          originLanding = "https://${services.butler.name}";
          basicSecretFile = config.sauce.secrets."sso/kettle-butler".path;
          preferShortUsername = true;
          scopeMaps.kettle_butler_users = ["openid" "profile" "groups"];
        };

        systems.oauth2.kettle-ledger = {
          displayName = services.ledger.title;
          originUrl = "https://${services.ledger.name}/auth/callback";
          originLanding = "https://${services.ledger.name}";
          basicSecretFile = config.sauce.secrets."sso/kettle-ledger".path;
          preferShortUsername = true;
          scopeMaps.kettle_ledger_users = ["openid" "profile" "groups"];
        };
      };
    };

    sauce.secrets =
      lib.genAttrs [
        "kanidm/idm-admin-password"
        "sso/librechat"
        "sso/litellm"
        "sso/freshrss"
        "sso/kettle-forge"
        "sso/ingestarr"
      ] (_: {owner = "kanidm";})
      // {
        "kanidm/people" = {
          maxLength = 1020;
          owner = "kanidm";
          restartUnits = ["kanidm.service"];
        };
        "sso/kettle-butler" = {
          generator = {
            encoding = "base64url";
            min = 64;
            max = 128;
          };
          owner = "kanidm";
          restartUnits = ["kanidm.service"];
        };
        "sso/kettle-ledger" = {
          generator = {
            encoding = "base64url";
            min = 64;
            max = 128;
          };
          owner = "kanidm";
          restartUnits = ["kanidm.service"];
        };
      };

    users.users.kanidm.extraGroups = ["caddy"];
    security.acme.certs.${zone}.reloadServices = ["kanidm.service"];

    systemd.services.kanidm = {
      after = ["wireguard-wg0.service" "acme-finished-${zone}.target"];
      wants = ["wireguard-wg0.service" "acme-finished-${zone}.target"];
    };
  };
}
