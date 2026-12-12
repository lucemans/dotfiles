_: let
  inherit (import ./topology.nix) forge;
  inherit (import ../../network/hosts.nix) hosts;
  inherit (import ../../network/services.nix) services;
in {
  flake.nixosModules.kettleForge = {config, ...}: {
    assertions = [
      {
        assertion = config.networking.hostName == forge.host;
        message = "kettleForge is imported on ${config.networking.hostName}, but modules/services/kettle/topology.nix names ${forge.host} as the forge's host.";
      }
    ];

    sops.secrets.kettle_forge_github_token.mode = "0400";
    sauce.secrets."sso/kettle-forge" = {};

    services.kettle-forge = {
      enable = true;
      oidcClientSecretFile = config.sauce.secrets."sso/kettle-forge".path;
      githubTokenFile = config.sops.secrets.kettle_forge_github_token.path;
      settings = {
        listen = "0.0.0.0:${toString forge.port}";
        host = "forge.localhost";
        web = {
          public_url = "https://${services.forge.name}";
          allowed_origins = [
            "https://${services.code.name}"
            "http://127.0.0.1:3600"
            "http://${hosts.v3x-fighter.address}:3600"
          ];
        };
        ssh = {
          listen = "0.0.0.0:${toString forge.sshPort}";
          host = "100.127.0.11";
        };
        oidc = {
          issuer = "https://${services.auth.name}/oauth2/openid/kettle-forge";
          client_id = "kettle-forge";
          group_claim = "groups";
          required_group = "kettle_forge_users@${services.auth.name}";
        };
      };
    };

    environment.systemPackages = [config.services.kettle-forge.package];
  };
}
