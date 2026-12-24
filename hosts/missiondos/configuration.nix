_: {
  flake.nixosModules.missiondos = {
    self,
    modulesPath,
    pkgs,
    ...
  }: let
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
    imports = [
      (modulesPath + "/installer/sd-card/sd-image-aarch64.nix")
      self.nixosModules.peripheral
      self.nixosModules.wireguard
    ];

    networking.hostName = "v3x-missiondos";
    networking.networkmanager = {
      enable = true;
      wifi.scanRandMacAddress = false;
    };
    time.timeZone = "Europe/Amsterdam";
    boot.supportedFilesystems.zfs = false;
    boot.extraModprobeConfig = ''
      options brcmfmac roamoff=1 feature_disable=0x2282000
      options cfg80211 ieee80211_regdom=NL
    '';

    services.cage = {
      enable = true;
      user = "luc";
      program = "${pkgs.chromium}/bin/chromium --kiosk --no-first-run file://${helloPage}";
      environment.WLR_LIBINPUT_NO_DEVICES = "1";
      restartIfChanged = true;
    };
    systemd.services.cage-tty1.serviceConfig.Restart = "always";
    fonts.enableDefaultPackages = true;

    system.stateVersion = "26.05";
  };
}
