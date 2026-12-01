{
  flake.homeModules.chromium = {
    config,
    pkgs,
    lib,
    ...
  }: let
    createChromiumExtensionFor = browserVersion: {
      id,
      hash,
      version,
    }: {
      inherit id;
      crxPath = pkgs.fetchurl {
        url = "https://clients2.google.com/service/update2/crx?response=redirect&acceptformat=crx2,crx3&prodversion=${browserVersion}&x=id%3D${id}%26installsource%3Dondemand%26uc";
        name = "${id}.crx";
        inherit hash;
      };
      inherit version;
    };
    createChromiumExtension = createChromiumExtensionFor (
      lib.versions.major pkgs.ungoogled-chromium.version
    );

    extensions = {
      ublockOrigin = {
        id = "fkgkibajhfbepljeaefdnfnegdcjomkh";
        crxPath = pkgs.fetchurl {
          url = "https://github.com/gorhill/uBlock/releases/download/1.75.0/uBlock0_1.75.0.chromium.crx";
          hash = "sha256-1ojtPwJi7E+L3NTI9lmHxURMVgrrOHqeAqyh+s36cEY=";
        };
        version = "1.75.0";
      };
      openlvConnect = {
        id = "dapplinkbcfogipppfhfpdbipkhhkppo";
        crxPath = pkgs.fetchurl {
          url = "https://github.com/open-lavatory/extension/releases/download/v0.0.3/openlv-connect-0.0.3-chrome.crx";
          hash = "sha256-6tDkxBodzSCrevEIsaxfk0o7OZeVqQvk2OiyJdNFeGU=";
        };
        version = "0.0.3";
      };
      bitwarden = createChromiumExtension {
        id = "nngceckbapebfimnlniiiahkandclblb";
        hash = "sha256-8v63/EbSVQvvm2mvHMNYrqJrkKlHZF+d4W7BTZKW72k=";
        version = "2026.10.0";
      };
      framesh = createChromiumExtension {
        id = "ldcoohedfbjoobcadoglnnmmfbdlmmhf";
        hash = "sha256-oUhtmd6MXjOhOwp45c1Jq1j4k0CKgdBdIz/2x6ebzH8=";
        version = "0.12.1";
      };
      sponsorblock = createChromiumExtension {
        id = "mnjggcdmjocbbbhaepdhchncahnbgone";
        hash = "sha256-VYf+K2qZRhAcoN3nxu/nanVcXuW21uY9/EjH9zbNtP8=";
        version = "6.1.6";
      };
      iStillDontCareAboutCookies = createChromiumExtension {
        id = "edibdbjcniadpccecjdfdjjppcpchdlm";
        hash = "sha256-RrbNwwND3Sl8bTTZF5xeHMHuQEyOY7FU3vFY4TAQw30=";
        version = "1.1.9";
      };
    };
  in {
    options.v3x.chromium.extensions = lib.mkOption {
      type = lib.types.listOf (lib.types.enum (lib.attrNames extensions));
      default = [
        "ublockOrigin"
        "openlvConnect"
        "bitwarden"
        "framesh"
        "sponsorblock"
        "iStillDontCareAboutCookies"
      ];
      description = "Names of the extensions from this module to install.";
    };

    config = {
      xdg.mimeApps.defaultApplications = {
        "text/html" = "chromium-browser.desktop";
        "x-scheme-handler/http" = "chromium-browser.desktop";
        "x-scheme-handler/https" = "chromium-browser.desktop";
      };

      programs.chromium = {
        enable = true;
        package = pkgs.ungoogled-chromium;
        extensions = map (name: extensions.${name}) config.v3x.chromium.extensions;
      };
    };
  };
}
