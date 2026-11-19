_: {
  flake.nixosModules.voice = {
    self,
    config,
    pkgs,
    ...
  }: {
    imports = [
      self.nixosModules.peripheral
    ];

    boot.loader.grub.enable = true;
    # Blocks the unpatched SCTP kernel bug of the nginx2root root chain (Xint); drop once the kernel has the fix.
    boot.extraModprobeConfig = ''
      install sctp ${pkgs.coreutils}/bin/false
    '';
    networking.hostName = "v3x-voice";
    networking.useDHCP = true;
    time.timeZone = "Europe/Amsterdam";

    sops = {
      age.keyFile = "/var/lib/sops-nix/key.txt";
      defaultSopsFile = ../../config/voice.sops.yaml;
      secrets = {
        acme_cloudflare_token = {};
        voice_component = {};
        voice_turn = {
          owner = "turnserver";
          mode = "0440";
        };
      };
    };

    security.acme = {
      acceptTerms = true;
      certs."voice.channel" = {
        email = "luc@lucemans.nl";
        domain = "*.voice.channel";
        extraDomainNames = ["voice.channel"];
        dnsProvider = "cloudflare";
        extraLegoFlags = ["--dns.propagation.wait=60s"];
        credentialFiles.CF_DNS_API_TOKEN_FILE =
          config.sops.secrets.acme_cloudflare_token.path;
        group = "voice-channel-certs";
        reloadServices = ["prosody.service"];
      };
    };

    users.groups.voice-channel-certs.members = ["prosody" "nginx"];

    # nginx2root (CVE-2026-123007, CVE-2026-123633 and three more) is fixed in 1.30.7; the locked nixpkgs has 1.30.5. Drop once it does.
    services.nginx.package = pkgs.nginxStable.overrideAttrs {
      version = "1.30.7";
      src = pkgs.fetchurl {
        url = "https://nginx.org/download/nginx-1.30.7.tar.gz";
        hash = "sha256-JWW1yDcFDpWPcPsPc8SOK8pFQq00n9NW9G+wxyYQvG4=";
      };
    };

    services.voice-channel = {
      enable = true;
      domain = "voice.channel";
      admins = ["admin@voice.channel"];
      certificates.useACMEHost = "voice.channel";
      componentSecretFile = config.sops.secrets.voice_component.path;
      turn.secretFile = config.sops.secrets.voice_turn.path;
      openFirewall = true;
    };

    environment.systemPackages = with pkgs; [
      sops
      age
      net-tools
    ];

    system.stateVersion = "26.05";
  };
}
