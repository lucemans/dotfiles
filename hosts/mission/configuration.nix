{wallpaper, ...}: let
  inherit (import ../../modules/network/topology.nix) hub;
  inherit (import ../../modules/network/hosts.nix) hosts;
in {
  flake.nixosModules.mission = {
    self,
    config,
    pkgs,
    ...
  }: let
    missionNiriConfig =
      pkgs.runCommand "mission-niri-config.kdl" {
        nativeBuildInputs = [config.programs.niri.package];
      } ''
        install -Dm644 ${./niri.kdl} $out
        niri validate --config $out
      '';
    missionNiriSession = pkgs.writeShellScript "mission-niri-session" ''
      export NIRI_CONFIG=/etc/niri/config.kdl
      exec ${config.programs.niri.package}/bin/niri-session
    '';
    niriAction = action:
      pkgs.writeShellScript "mission-${action}" ''
        for niriSocket in /run/user/1000/niri.*.sock; do
          if [ ! -S "$niriSocket" ]; then
            continue
          fi

          if ${pkgs.util-linux}/bin/runuser -u luc -- ${pkgs.coreutils}/bin/env NIRI_SOCKET="$niriSocket" ${config.programs.niri.package}/bin/niri msg action ${action}; then
            exit 0
          fi
        done

        exit 1
      '';
  in {
    imports = [
      self.nixosModules.peripheral
      self.nixosModules.wireguard
      self.nixosModules.nodeMetrics
      self.nixosModules.dns
      self.nixosModules.missionUptime
      self.nixosModules.missionGrafana
      self.nixosModules.missionDisplay
      self.nixosModules.launchpi
    ];

    hardware.facter.reportPath = ./facter.json;
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;
    networking.hostName = "v3x-mission";
    networking.networkmanager.enable = true;
    time.timeZone = "Europe/Amsterdam";

    sops = {
      age.keyFile = "/home/luc/.config/sops/age/keys.txt";
      defaultSopsFile = ../../config/mission.sops.yaml;
    };

    sauce = {
      recipient = "age1qsfltp6cflrem8mzjfkavd3kadz822wcehzpsusky65zmzmcxvvsu94j7r";
      adminRecipients.age = ["age138hwuu082j7xx6vy3u88nw8kjmdjky4sz4gxx9jtpe8gsmwjqdcqp3ddw8"];
      adminRecipients.pgp = ["716C1889C8EBE5C434C106C4C3575672485E2CEC"];
      identityFile = "/home/luc/.config/sops/age/keys.txt";
      defaultDir = ../../config;
    };

    programs.niri.enable = true;
    environment.etc."niri/config.kdl".source = missionNiriConfig;

    services.greetd = {
      enable = true;
      settings.initial_session = {
        command = missionNiriSession;
        user = "luc";
      };
      settings.default_session = {
        command = missionNiriSession;
        user = "luc";
      };
    };

    systemd.user.services.niri.enableDefaultPath = false;
    systemd.user.services.swaybg = {
      wantedBy = ["graphical-session.target"];
      partOf = ["graphical-session.target"];
      serviceConfig.ExecStart = "${pkgs.swaybg}/bin/swaybg -i ${wallpaper} -m fill";
    };

    systemd.services.mission-display-off.serviceConfig = {
      Type = "oneshot";
      ExecStart = niriAction "power-off-monitors";
    };

    systemd.services.mission-display-on.serviceConfig = {
      Type = "oneshot";
      ExecStart = niriAction "power-on-monitors";
    };

    networking.firewall.allowedTCPPorts = [
      30303
      9200
      8545
      3000
    ];
    networking.firewall.allowedUDPPorts = [
      30303
      9200
      8545
    ];
    networking.firewall.extraCommands = ''
      iptables -A nixos-fw -i wg0 -s ${hosts.${hub}.address} -p tcp -m multiport --dports 3000,3001,7778 -j ACCEPT
    '';
    networking.firewall.extraStopCommands = ''
      iptables -D nixos-fw -i wg0 -s ${hosts.${hub}.address} -p tcp -m multiport --dports 3000,3001,7778 -j ACCEPT 2>/dev/null || true
    '';

    environment.systemPackages = [
      pkgs.kitty.terminfo
      pkgs.net-tools
      pkgs.sops
      pkgs.age
    ];

    system.stateVersion = "26.05";
  };
}
