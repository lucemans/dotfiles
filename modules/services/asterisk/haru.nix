{pkgs, ...}: let
  inherit (import ../../network/services.nix) services;

  host = "127.0.0.1";
  port = 9092;

  bridge =
    pkgs.writers.writePython3Bin "haru-phone" {
      libraries = [pkgs.python3Packages.websockets];
      flakeIgnore = ["E501"];
    }
    (builtins.readFile ./haru-phone.py);
in {
  _module.args.haru_phone = "${host}:${toString port}";

  systemd.services.haru-phone = {
    description = "Phone calls with Haru over AudioSocket";
    wantedBy = ["multi-user.target"];
    serviceConfig = {
      ExecStart = "${bridge}/bin/haru-phone ${host} ${toString port} ws://${services.llamaMediabus.upstream}/upstream/haru-4b/v1/dialogue";
      DynamicUser = true;
      Restart = "on-failure";
      RestartSec = 2;
    };
  };
}
