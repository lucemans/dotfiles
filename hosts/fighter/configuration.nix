{
  flake.nixosModules.fighter = {
    inputs,
    self,
    pkgs,
    lib,
    config,
    ...
  }: {
    imports = [
      self.nixosModules.wireguard
      self.nixosModules.nodeMetrics
      self.nixosModules.dns
      self.nixosModules.audio
      self.nixosModules.spotify
      self.nixosModules.development
      self.nixosModules.clearurlsClipboard
      self.nixosModules.workstation
      self.nixosModules.ttsSpeak
      self.nixosModules.gaming
      self.nixosModules.nix
      self.nixosModules.doubletake
      self.nixosModules.uxplay
      self.nixosModules.keyhold
      self.nixosModules.midjournal
      self.nixosModules.voxtype
      self.nixosModules.kettleClient
      self.nixosModules.duplexClient
      self.nixosModules.kettleRunner
    ];

    services.kettle-runner = {
      drainTimeout = 300;
      inhibitSleep = "block";
    };

    boot.loader = {
      efi.canTouchEfiVariables = true;
    };
    boot.lanzaboote = {
      enable = true;
      pkiBundle = "/var/lib/sbctl";
      configurationLimit = 10;
    };

    zramSwap = {
      enable = true;
      memoryPercent = 100;
    };
    boot.kernel.sysctl = {
      "vm.swappiness" = 180;
      "vm.page-cluster" = 0;
    };

    systemd.oomd.enableUserSlices = true;

    nix.gc.options = "--delete-older-than 14d";
    nix.optimise.automatic = true;
    nix.daemonCPUSchedPolicy = "batch";
    nix.daemonIOSchedClass = "idle";

    services.btrfs.autoScrub.enable = true;

    services.smartd = {
      enable = true;
      notifications = {
        x11.enable = false;
        systembus-notify.enable = true;
      };
    };

    fileSystems."/".options = ["compress=zstd"];
    fileSystems."/home".options = ["compress=zstd"];
    fileSystems."/nix".options = ["compress=zstd" "noatime"];

    fileSystems."/mnt/generator" = {
      device = "10.90.0.12:/";
      fsType = "nfs";
      options = [
        "vers=4.2"
        "_netdev"
        "nofail"
        "x-systemd.automount"
        "x-systemd.mount-timeout=15s"
        "x-gvfs-show"
        "x-gvfs-name=Generator"
      ];
    };

    services.scx = {
      enable = true;
      scheduler = "scx_bpfland";
    };

    networking.hostName = "v3x-fighter";
    boot.binfmt.emulatedSystems = ["aarch64-linux"];
    networking.networkmanager.enable = true;

    programs.clearurlsClipboard.enable = true;
    programs.discord.nvidiaRenderNode = "/dev/dri/by-path/pci-0000:01:00.0-render";
    programs.voxtype.vocabulary = {
      words = ["v3x" "v3xlabs" "k5a" "k5b" "k5c" "k5f" "k5l"];
      corrections = lib.listToAttrs (
        lib.concatMap (
          project: map (heard: lib.nameValuePair "${heard} ${project}" "kettle-${project}") ["kettle" "cattle"]
        )
        ["actions" "butler" "code" "forge" "ledger" "runner"]
      );
    };

    time.timeZone = "Europe/Amsterdam";

    services.xserver = {
      enable = true;
      videoDrivers = ["nvidia"];
      xkb = {
        layout = "us";
      };
    };
    hardware.graphics.enable = true;
    hardware.nvidia = {
      modesetting.enable = true;
      powerManagement.enable = true;
      powerManagement.finegrained = false;
      open = true;
      nvidiaSettings = true;
      package = config.boot.kernelPackages.nvidiaPackages.production;
    };
    hardware.enableRedistributableFirmware = true;
    hardware.nvidia-container-toolkit.enable = true;
    services.printing.enable = true;

    services.tailscale = {
      enable = true;
    };

    services.avahi = {
      enable = true;
      nssmdns4 = true;
    };

    programs.calls.enable = true;
    services.gnome.evolution-data-server.enable = true;

    services.pcscd = {
      enable = true;
    };

    virtualisation.docker = {
      enable = true;
      storageDriver = "btrfs";
      autoPrune.enable = true;
    };

    sops = {
      age.keyFile = "/var/lib/sops-nix/key.txt";
      defaultSopsFile = ../../config/fighter.sops.yaml;
    };

    sauce = {
      recipient = "age138hwuu082j7xx6vy3u88nw8kjmdjky4sz4gxx9jtpe8gsmwjqdcqp3ddw8";
      adminRecipients.age = ["age138hwuu082j7xx6vy3u88nw8kjmdjky4sz4gxx9jtpe8gsmwjqdcqp3ddw8"];
      adminRecipients.pgp = ["716C1889C8EBE5C434C106C4C3575672485E2CEC"];
      identityFile = "/var/lib/sops-nix/key.txt";
      defaultDir = ../../config;
    };

    home-manager.sharedModules = [
      inputs.sops-nix.homeManagerModules.sops
    ];

    home-manager.users.luc = {config, ...}: {
      sops = {
        age.keyFile = "/home/luc/.config/sops/age/keys.txt";
        defaultSopsFile = ../../config/fighter.sops.yaml;
        secrets = {
          ssh-public-key = {
            path = "/home/luc/.ssh/id_ed25519.pub";
            mode = "0644";
          };
          ssh-private-key = {
            path = "/home/luc/.ssh/id_ed25519";
            mode = "0600";
          };
          crates-io-token = {};
          npm-token = {};
        };
        templates = {
          cargo-credentials = {
            content = ''
              [registry]
              token = "${config.sops.placeholder.crates-io-token}"
            '';
            path = "/home/luc/.cargo/credentials.toml";
            mode = "0600";
          };
          npmrc = {
            content = ''
              //registry.npmjs.org/:_authToken=${config.sops.placeholder.npm-token}
            '';
            path = "/home/luc/.npmrc";
            mode = "0600";
          };
        };
      };
    };

    temple = {
      activateLinux.monitors = ["middle"];
      bar.monitors = {
        top = ["top"];
        bottom = ["middle"];
      };
    };

    systemd.services.kettle-runner.serviceConfig.CPUQuota = "1920%";
    systemd.slices.user.sliceConfig.CPUWeight = 400;
    systemd.services.kettle-runner.serviceConfig.AllowedCPUs = "0-9,12-21";

    users.users.luc = {
      isNormalUser = true;
      extraGroups = [
        "wheel"
        "networkmanager"
        "uucp"
        "video"
        "plugdev"
      ];
      packages = with pkgs; [];
    };

    users.groups.plugdev = {};

    services.udev.extraRules = ''
      # Xbox Kinect / Kinect for Xbox 360
      SUBSYSTEM=="usb", ATTR{idVendor}=="045e", ATTR{idProduct}=="02ae", MODE="0660", GROUP="plugdev", TAG+="uaccess"
      SUBSYSTEM=="usb", ATTR{idVendor}=="045e", ATTR{idProduct}=="02ad", MODE="0660", GROUP="plugdev", TAG+="uaccess"
      SUBSYSTEM=="usb", ATTR{idVendor}=="045e", ATTR{idProduct}=="02b0", MODE="0660", GROUP="plugdev", TAG+="uaccess"

      # Sometimes useful for libfreenect / USB device nodes
      SUBSYSTEM=="usb_device", ATTR{idVendor}=="045e", MODE="0660", GROUP="plugdev", TAG+="uaccess"
    '';

    # https://bugs.webkit.org/show_bug.cgi?id=324551: NVIDIA with explicit sync makes KWin drop WebKitGTK apps. Remove once a WebKitGTK release has the fix.
    environment.sessionVariables.WEBKIT_DISABLE_DMABUF_RENDERER = "1";

    environment.systemPackages = with pkgs; [
      vim
      wget
      micro
      curl
      git
      pciutils
      usbutils
      hackrf
      pcsclite
      pcsc-tools
      yubikey-manager
      openssl
      net-tools
    ];

    networking = {
      firewall = {
        enable = true;
        allowedUDPPortRanges = [
          {
            from = 60000;
            to = 60010;
          }
          {
            from = 1714;
            to = 1764;
          }
        ];
        allowedTCPPortRanges = [
          {
            from = 60000;
            to = 60010;
          }
          {
            from = 1714;
            to = 1764;
          }
        ];
        extraCommands = ''
          iptables -A nixos-fw -s 10.0.0.227 -p udp --sport 10000:20000 -j ACCEPT
          iptables -A nixos-fw -s 100.127.0.127 -p udp --sport 10000:20000 -j ACCEPT
        '';
      };

      hosts = {
        "127.0.0.2" = ["firefly.internal"];
        "127.0.0.3" = ["firefly-data.internal"];
      };
    };

    services.fstrim.enable = true;

    # services.angrr = {
    #   enable = true;
    #   period = "7d";
    # };

    nixpkgs.config.allowUnfree = true;

    nixpkgs.overlays = [
      (_final: prev: {
        # patool 4.0.5's archive tests fail under Python 3.14 in the Nix sandbox.
        pythonPackagesExtensions =
          prev.pythonPackagesExtensions
          ++ [
            (_pythonPackages: super: {
              patool = super.patool.overridePythonAttrs (_old: {
                doCheck = false;
              });
            })
          ];

        # Pending upstream merge of the SDRangel MCP branch.
        sdrangel = prev.sdrangel.overrideAttrs (_old: {
          version = "7.27.2-mcp";
          src = prev.fetchFromGitHub {
            owner = "srcejon";
            repo = "sdrangel";
            rev = "65e40f5f3355e583d9a626787a074a00d7b28108";
            hash = "sha256-W2aWBERipNbbekaEtzTMrHnh3CiglluaNb4fxhY9z44=";
          };
          patches =
            (_old.patches or [])
            ++ [
              (prev.writeText "sdrangel-mcp-static-constants.patch" ''
                diff --git a/sdrbase/dsp/spectrumvis.cpp b/sdrbase/dsp/spectrumvis.cpp
                index 1e05946f..eff4b613 100644
                --- a/sdrbase/dsp/spectrumvis.cpp
                +++ b/sdrbase/dsp/spectrumvis.cpp
                @@ -55,6 +55,8 @@ MESSAGE_CLASS_DEFINITION(SpectrumVis::MsgStartStop, Message)

                 const Real SpectrumVis::m_mult = (10.0f / log2(10.0f));
                +const int SpectrumVis::m_maxDataBins;
                +const int SpectrumVis::m_maxHistoryRows;

                 SpectrumVis::SpectrumVis(Real scalef) :
              '')
            ];
        });
      })
    ];

    system.stateVersion = "26.05";
  };
}
