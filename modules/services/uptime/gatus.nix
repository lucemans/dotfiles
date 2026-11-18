_: let
  monitors = import ./monitors.nix;
in {
  services.gatus = {
    enable = true;
    openFirewall = false;
    settings = {
      metrics = true;
      web = {
        address = "127.0.0.1";
        port = 8080;
      };
      endpoints = monitors.missionUptimeMonitors;
    };
  };
}
