_: {
  flake.nixosModules.teapot = {
    self,
    config,
    pkgs,
    ...
  }: {
    imports = [
      self.nixosModules.wireguard
      self.nixosModules.nodeMetrics
      self.nixosModules.dns
      self.nixosModules.proxy
      self.nixosModules.peripheral
      self.nixosModules.teapotInference
      self.nixosModules.piperSpeech
      self.nixosModules.litellm
      self.nixosModules.librechat
      self.nixosModules.searxng
      self.nixosModules.mealie
      self.nixosModules.freshrss
      self.nixosModules.kanidm
      self.nixosModules.garage
      self.nixosModules.attic
      self.nixosModules.asterisk
      self.nixosModules.mailHub
    ];

    programs.git = {
      enable = true;
      config = {
        user.name = "418teapotcat";
        user.email = "418teapotcat@users.noreply.github.com";
      };
    };

    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;
    networking.hostName = "v3x-teapot";
    networking.networkmanager.enable = true;
    time.timeZone = "Europe/Amsterdam";
    virtualisation.docker.enable = true;

    nixpkgs.config.allowUnfree = true;
    nixpkgs.config.cudaCapabilities = ["8.6"];
    hardware.graphics.enable = true;
    services.xserver.videoDrivers = ["nvidia"];
    hardware.nvidia = {
      open = false;
      package = config.boot.kernelPackages.nvidiaPackages.latest;
    };

    sops = {
      age.keyFile = "/home/luc/.config/sops/age/keys.txt";
      defaultSopsFile = ../../config/418.sops.yaml;
      secrets = {
        teapot_github_pat = {};
      };
    };

    sauce = {
      recipient = "age17w63cmtlu9jvh7sr3ru6stn2mkjgcjfksnxcnsxj47akdc88gq6qytsv86";
      adminRecipients.age = ["age138hwuu082j7xx6vy3u88nw8kjmdjky4sz4gxx9jtpe8gsmwjqdcqp3ddw8"];
      adminRecipients.pgp = ["716C1889C8EBE5C434C106C4C3575672485E2CEC"];
      identityFile = "/var/lib/sops-nix/key.txt";
      defaultDir = ../../config;
    };

    networking.firewall.allowedTCPPorts = [
    ];
    networking.firewall.allowedUDPPorts = [
    ];

    environment.systemPackages = with pkgs; [
      sops
      age
      claude-code
      github-cli
      net-tools
      rtk
    ];

    system.stateVersion = "26.05";
  };
}
