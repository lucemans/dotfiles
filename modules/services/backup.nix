_: {
  flake.nixosModules.backup = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.v3x.backup;

    kinds = {
      env = {
        secrets.env = {};
        job = secret: {environmentFile = secret "env";};
      };
      ssh = {
        secrets = {
          ssh-key = {
            generator.keypair = "ssh-ed25519";
            mode = "0400";
          };
          known-hosts = {};
        };
        job = secret: {extraOptions = ["sftp.args='-i ${secret "ssh-key"} -o UserKnownHostsFile=${secret "known-hosts"} -o StrictHostKeyChecking=yes'"];};
      };
    };

    destinations = {
      b4 = "env";
      hsbr1 = "ssh";
    };
    uploads = lib.mapAttrs (_: kind: kinds.${kind}) (lib.getAttrs cfg.destinations destinations);

    btrfs = lib.getExe' pkgs.btrfs-progs "btrfs";

    restic = destination: name: "restic/${lib.removePrefix "v3x-" config.networking.hostName}/${destination}/${name}";

    isSubvolume = path: (config.fileSystems.${path}.fsType or null) == "btrfs";
    subvolumes = lib.filter isSubvolume cfg.paths;
  in {
    options.v3x.backup = {
      enable = lib.mkEnableOption "nightly restic backups";

      destinations = lib.mkOption {
        type = lib.types.nonEmptyListOf (lib.types.enum (lib.attrNames destinations));
        description = "Repositories to back up to, by name.";
      };

      paths = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        description = "Directories to back up. Mount points of btrfs subvolumes are snapshotted first.";
      };

      exclude = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [];
        description = "Paths to leave out, as they appear on the running system.";
      };

      schedule = lib.mkOption {
        type = lib.types.str;
        default = "04:00";
        description = "systemd calendar expression for the nightly run.";
      };
    };

    config = lib.mkIf cfg.enable {
      sauce.secrets = lib.concatMapAttrs (destination: kind:
        {
          ${restic destination "repository"} = {};
          ${restic destination "password"}.once = {
            encoding = "base64url";
            min = 64;
            max = 128;
          };
        }
        // lib.mapAttrs' (name: lib.nameValuePair (restic destination name)) kind.secrets)
      uploads;

      services.restic.backups = lib.mapAttrs (destination: kind: let
        secret = name: config.sauce.secrets.${restic destination name}.path;
      in
        {
          repositoryFile = secret "repository";
          passwordFile = secret "password";
          initialize = true;

          inherit (cfg) paths exclude;

          timerConfig = {
            OnCalendar = cfg.schedule;
            RandomizedDelaySec = "15m";
            Persistent = true;
          };
          pruneOpts = [
            "--keep-daily 30"
            "--keep-monthly 3"
            "--group-by host"
          ];
          runCheck = true;
        }
        // kind.job secret)
      uploads;

      systemd.services = lib.mkIf (subvolumes != []) (lib.concatMapAttrs (destination: _: let
          snapshotRoot = "/var/lib/restic-snapshots/${destination}";
          snapshots = "v3x-backup-snapshots-${destination}";
          snapshotOf = path: "${snapshotRoot}/${lib.replaceStrings ["/"] ["-"] (lib.removePrefix "/" path)}";

          deleteSnapshots =
            lib.concatMapStringsSep "\n" (path: ''
              if [ -e ${snapshotOf path} ]; then
                ${btrfs} subvolume delete ${snapshotOf path}
              fi
            '')
            subvolumes;
        in {
          "restic-backups-${destination}" = {
            requires = ["${snapshots}.service"];
            after = ["${snapshots}.service"];
            serviceConfig.BindReadOnlyPaths = map (path: "${snapshotOf path}:${path}") subvolumes;
          };

          ${snapshots} = {
            description = "Read-only btrfs snapshots for the ${destination} restic backup";
            unitConfig.StopWhenUnneeded = true;
            serviceConfig = {
              Type = "oneshot";
              RemainAfterExit = true;
            };
            script = ''
              set -eu
              mkdir -p ${snapshotRoot}
              ${deleteSnapshots}
              ${lib.concatMapStringsSep "\n" (path: "${btrfs} subvolume snapshot -r ${path} ${snapshotOf path}") subvolumes}
            '';
            preStop = ''
              set -eu
              ${deleteSnapshots}
            '';
          };
        })
        uploads);
    };
  };
}
