_: {
  flake.nixosModules.missiondos = {
    self,
    modulesPath,
    ...
  }: {
    imports = [
      (modulesPath + "/installer/sd-card/sd-image-aarch64.nix")
      self.nixosModules.peripheral
      self.nixosModules.wireguard
      self.nixosModules.missiondosDisplay
    ];

    networking.hostName = "v3x-missiondos";
    networking.networkmanager = {
      enable = true;
      wifi.powersave = false;
      wifi.scanRandMacAddress = false;
    };
    time.timeZone = "Europe/Amsterdam";
    boot.supportedFilesystems.zfs = false;
    boot.extraModprobeConfig = ''
      options brcmfmac roamoff=1 feature_disable=0x2282000
      options cfg80211 ieee80211_regdom=NL
    '';

    system.stateVersion = "26.05";
  };
}
