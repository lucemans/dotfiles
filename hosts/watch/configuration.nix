_: {
  flake.nixosModules.watch = {
    self,
    lib,
    pkgs,
    ...
  }: {
    imports = [
      self.nixosModules.peripheral
      self.nixosModules.wireguard
      self.nixosModules.nodeMetrics
      self.nixosModules.dns
      self.nixosModules.vaultwarden
      self.nixosModules.cliproxy
      self.nixosModules.usage
      self.nixosModules.ingestarr
      self.nixosModules.mailStore
      self.nixosModules.ntfy
      self.nixosModules.duplex
      self.nixosModules.dmn
      self.nixosModules.radicale
      self.nixosModules.kettleButler
      self.nixosModules.kettleLedger
      self.nixosModules.backup
    ];

    v3x.backup = {
      enable = true;
      destinations = ["b4" "hsbr1"];
    };

    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    boot.initrd.systemd.enable = true;
    boot.initrd.availableKernelModules = ["igc"];
    boot.initrd.network = {
      enable = true;
      ssh = {
        enable = true;
        port = 2222;
        hostKeys = ["/etc/secrets/initrd/ssh_host_ed25519_key"];
        authorizedKeyFiles = [../../config/id_ed25519.pub.key];
      };
    };

    disko.tests = {
      enableOCR = true;
      bootCommands = ''
        machine.wait_for_text("[Pp]assphrase for")
        machine.send_chars("secretsecret\n")
      '';
      extraConfig = {
        boot.initrd.network.ssh.hostKeys = lib.mkForce [
          (pkgs.runCommand "initrd-test-host-key" {nativeBuildInputs = [pkgs.openssh];} ''
            ssh-keygen -t ed25519 -N "" -f key
            mv key $out
          '')
        ];
      };
    };

    boot.kernelParams = ["ip=dhcp"];

    boot.blacklistedKernelModules = ["iwlwifi"];

    fileSystems."/persist".neededForBoot = true;

    preservation = {
      enable = true;
      preserveAt."/persist" = {
        files = [
          {
            file = "/etc/machine-id";
            inInitrd = true;
          }
        ];
        directories = [
          "/etc/secrets"
          {
            directory = "/var/lib/acme";
            user = "acme";
            group = "acme";
          }
          "/var/lib/cli-proxy-api"
          {
            directory = "/var/lib/private/dmn";
            user = "-";
            group = "-";
            mode = "0700";
            configureParent = true;
            parent.mode = "0700";
          }
          "/var/lib/docker"
          "/var/lib/duplex-server"
          "/var/lib/nixos"
          {
            directory = "/var/lib/private/ingestarr";
            user = "-";
            group = "-";
            mode = "0700";
            configureParent = true;
            parent.mode = "0700";
          }
          {
            directory = "/var/lib/private/kettle-butler";
            user = "-";
            group = "-";
            mode = "0700";
            configureParent = true;
            parent.mode = "0700";
          }
          {
            directory = "/var/lib/private/kettle-ledger";
            user = "-";
            group = "-";
            mode = "0700";
            configureParent = true;
            parent.mode = "0700";
          }
          {
            directory = "/var/lib/private/metered-usage";
            user = "-";
            group = "-";
            mode = "0700";
            configureParent = true;
            parent.mode = "0700";
          }
          {
            directory = "/var/lib/private/ntfy-sh";
            user = "-";
            group = "-";
            mode = "0700";
            configureParent = true;
            parent.mode = "0700";
          }
          "/var/lib/postfix"
          {
            directory = "/var/lib/radicale";
            user = "radicale";
            group = "radicale";
            mode = "0750";
          }
          {
            directory = "/var/lib/redis-rspamd";
            user = "redis-rspamd";
            group = "redis-rspamd";
            mode = "0700";
          }
          {
            directory = "/var/lib/rspamd";
            user = "rspamd";
            group = "rspamd";
            mode = "0700";
          }
          "/var/lib/sbctl"
          "/var/lib/systemd"
          "/var/lib/vaultwarden"
          {
            directory = "/var/lib/vmail";
            user = "vmail";
            group = "vmail";
            mode = "0700";
          }
          "/var/lib/wireguard"
          "/var/log"
        ];
      };
    };

    systemd.suppressedSystemUnits = ["systemd-machine-id-commit.service"];

    services.openssh.hostKeys = [
      {
        path = "/persist/etc/ssh/ssh_host_ed25519_key";
        type = "ed25519";
      }
    ];

    sops = {
      age.keyFile = "/persist/var/lib/sops-nix/key.txt";
      age.sshKeyPaths = [];
      defaultSopsFile = ../../config/watch.sops.yaml;
    };

    sauce = {
      recipient = "age1n7jujacv5qkqnsp45pl69wppun0j5exntvzg9nk5q88unal70ynq60wm9u";
      adminRecipients.age = ["age138hwuu082j7xx6vy3u88nw8kjmdjky4sz4gxx9jtpe8gsmwjqdcqp3ddw8"];
      adminRecipients.pgp = ["716C1889C8EBE5C434C106C4C3575672485E2CEC"];
      identityFile = "/persist/var/lib/sops-nix/key.txt";
      defaultDir = ../../config;
    };

    virtualisation.docker.enable = true;

    networking.hostName = "v3x-watch";
    networking.useDHCP = true;
    time.timeZone = "Europe/Amsterdam";

    environment.systemPackages = with pkgs; [
      sops
      age
    ];

    system.stateVersion = "26.05";
  };
}
