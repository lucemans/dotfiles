{inputs, ...}: {
  flake.nixosModules.peter = {
    self,
    config,
    lib,
    pkgs,
    ...
  }: {
    imports = [
      inputs.home-manager.nixosModules.home-manager
      self.nixosModules.peripheral
      self.nixosModules.wireguard
      self.nixosModules.dns
    ];

    boot.loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };

    networking.hostName = "v3x-peter";
    networking.networkmanager.enable = true;

    time.timeZone = "Europe/Amsterdam";

    i18n.defaultLocale = "en_US.UTF-8";
    i18n.extraLocaleSettings = lib.genAttrs [
      "LC_ADDRESS"
      "LC_IDENTIFICATION"
      "LC_MEASUREMENT"
      "LC_MONETARY"
      "LC_NAME"
      "LC_NUMERIC"
      "LC_PAPER"
      "LC_TELEPHONE"
      "LC_TIME"
    ] (_: "nl_NL.UTF-8");

    services.xserver = {
      enable = true;
      xkb = {
        layout = "nl";
        variant = "us";
      };
    };
    console.keyMap = "nl";

    services.desktopManager.plasma6.enable = true;
    services.displayManager.sddm.enable = true;

    systemd.user.targets.plasma-workspace = {
      overrideStrategy = "asDropin";
      wants = ["app-org.kde.krdpserver.service"];
    };

    systemd.user.services.krdp-connect-notice = {
      wantedBy = ["plasma-workspace.target"];
      path = [pkgs.systemd pkgs.libnotify];
      serviceConfig.Restart = "always";
      script = ''
        journalctl --user --unit app-org.kde.krdpserver.service --follow --lines 0 --output cat |
          while read -r line; do
            case $line in
              *"New client connected:"*)
                notify-send --app-name "Remote help" --icon preferences-system-network-remote --expire-time 0 "Luc is connected to this computer"
                ;;
            esac
          done
      '';
    };

    services.pulseaudio.enable = false;
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    services.printing.enable = true;

    programs.firefox.enable = true;

    environment.etc."xdg/kwinrulesrc".text = lib.generators.toINI {} {
      General = {
        count = 1;
        rules = "cashflow";
      };
      cashflow = {
        Description = "Cashflow popups";
        wmclass = "cashflowapp.exe";
        wmclassmatch = 1;
        wmclasscomplete = false;
        acceptfocus = true;
        acceptfocusrule = 2;
        fsplevel = 0;
        fsplevelrule = 2;
      };
    };

    users.users.peter = {
      isNormalUser = true;
      description = "Peter Hissink";
      extraGroups = ["networkmanager" "wheel"];
      packages = with pkgs; [
        kdePackages.kate
        libreoffice-qt
        hunspellDicts.nl_NL
        hunspellDicts.en_US
        (pkgs.makeDesktopItem {
          name = "cashflow";
          desktopName = "Cashflow 5";
          exec = lib.getExe (import ./cashflow.nix {inherit pkgs;});
          icon = "accessories-calculator";
          categories = ["Office" "Finance"];
        })
      ];
    };

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "backup";
      users.peter = {
        imports = [self.homeModules.chromium];
        home.stateVersion = config.system.stateVersion;
        xdg.mimeApps.enable = true;
        v3x.chromium.extensions = [
          "ublockOrigin"
          "sponsorblock"
          "iStillDontCareAboutCookies"
        ];
      };
    };

    system.stateVersion = "26.05";
  };
}
