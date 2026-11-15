{inputs, ...}: let
  socket = "/run/github-reader/socket";
in {
  perSystem = {
    pkgs,
    lib,
    ...
  }: {
    packages.github-reader-mcp = pkgs.rustPlatform.buildRustPackage {
      pname = "github-reader";
      version = "0.1.0";
      src = lib.fileset.toSource {
        root = ./.;
        fileset = lib.fileset.unions [./Cargo.toml ./Cargo.lock ./src];
      };
      cargoLock.lockFile = ./Cargo.lock;
    };
  };

  flake.nixosModules.tools = {
    config,
    pkgs,
    ...
  }: {
    sops.secrets.github_reader_token.restartUnits = ["github-reader.service"];

    systemd.sockets.github-reader = {
      wantedBy = ["sockets.target"];
      socketConfig = {
        ListenStream = socket;
        SocketUser = "luc";
        SocketMode = "0600";
      };
    };

    systemd.services.github-reader = {
      serviceConfig = {
        ExecStart = "${inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.github-reader-mcp}/bin/github-reader";
        DynamicUser = true;
        LoadCredential = "token:${config.sops.secrets.github_reader_token.path}";
        CapabilityBoundingSet = "";
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        PrivateDevices = true;
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        RestrictAddressFamilies = ["AF_UNIX" "AF_INET" "AF_INET6"];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        SystemCallArchitectures = "native";
        SystemCallFilter = ["@system-service" "~@privileged"];
      };
    };

    agentRuntime.toolsets.base.devices = [(dirOf socket)];
  };
}
