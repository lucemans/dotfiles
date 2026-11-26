{
  flake.nixosModules.garage = {
    config,
    lib,
    pkgs,
    ...
  }: let
    garage = lib.getExe config.services.garage.package;
    bucket = "kaneo-uploads";
  in {
    sauce = {
      secrets = {
        "garage/rpc-secret" = {
          generator = {
            encoding = "hex";
            bytes = 32;
          };
          mode = "0400";
        };
        "garage/kaneo-key-id" = {
          once = {
            encoding = "base64url";
            min = 64;
            max = 128;
            prefix = "gk";
          };
          mode = "0400";
        };
        "garage/kaneo-secret-key" = {
          once = {
            encoding = "base64url";
            min = 64;
            max = 128;
          };
          mode = "0400";
        };
      };

      templates.teapot_garage_env = {
        mode = "0400";
        content = ''
          GARAGE_RPC_SECRET=${config.sauce.placeholder."garage/rpc-secret"}
          GARAGE_DEFAULT_ACCESS_KEY=${config.sauce.placeholder."garage/kaneo-key-id"}
          GARAGE_DEFAULT_SECRET_KEY=${config.sauce.placeholder."garage/kaneo-secret-key"}
        '';
      };
    };

    services.garage = {
      enable = true;
      package = pkgs.garage_2;
      environmentFile = config.sauce.templates.teapot_garage_env.path;
      extraEnvironment.GARAGE_DEFAULT_BUCKET = bucket;

      settings = {
        replication_factor = 1;
        db_engine = "sqlite";
        rpc_bind_addr = "127.0.0.1:3901";
        s3_api = {
          api_bind_addr = "${config.v3x.address}:3900";
          s3_region = "garage";
        };
      };
    };

    systemd.services.garage = {
      after = ["wireguard-wg0.service"];
      wants = ["wireguard-wg0.service"];
      serviceConfig = {
        ExecStart = lib.mkForce "${garage} server --single-node --default-bucket";
      };
    };
  };
}
