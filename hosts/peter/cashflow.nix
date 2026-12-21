{pkgs}: let
  cashflow = pkgs.fetchurl {
    url = "http://updates.cwm.invers.nl/Cashflow/Production/cashflow.all.to.5.1.0.83.wyu";
    hash = "sha256-cvanxcMFkeSBhhChR6AUyCRRWPnC9f3F5gKk6slvWZw=";
  };
  importer = pkgs.fetchurl {
    url = "http://updates.cwm.invers.nl/ConvertService/Production/bankingtools.import.all.to.1.0.0.91.wyu";
    hash = "sha256-vpLBy8JLOYa0qaq+fqO7M/cRTboqBMZmV11oc8W9Plo=";
  };
  downloader = pkgs.fetchurl {
    url = "http://updates.cwm.invers.nl/AutoDownloader/Release/autodownloader.all.to.1.0.0.14.wyu";
    hash = "sha256-uw2B9vcuH++yIxTJuRtfeqvV7g+51+YEtsc8boxdoCU=";
  };
  dotnet40 = pkgs.fetchurl {
    url = "https://download.microsoft.com/download/9/5/A/95A9616B-7A37-4AF6-BC36-D6EA96C8DAAE/dotNetFx40_Full_x86_x64.exe";
    hash = "sha256-ZeBkJY8uQYgWswT2Rv+eh68QHkyVUqsGS7dNKBw4ZZ8=";
  };
  dotnet48 = pkgs.fetchurl {
    url = "https://download.visualstudio.microsoft.com/download/pr/7afca223-55d2-470a-8edc-6a1739ae3252/abd170b4b0ec15ad0222a809b761a036/ndp48-x86-x64-allos-enu.exe";
    hash = "sha256-lYidbePyBwwHeQrWzyAA0z2aG9/Go4FyWrgqscMU/VM=";
  };
  wineserver = pkgs.wine64Packages.minimal.overrideAttrs (old: {
    patches = old.patches ++ [./wine-registry.patch];
    buildFlags = ["server/wineserver"];
    installPhase = ''
      install -Dm755 server/wineserver "$out/bin/wineserver"
      ln -s ${pkgs.wine}/share "$out/share"
    '';
  });
  files =
    pkgs.runCommand "cashflow-5.1.0.83" {
      nativeBuildInputs = [pkgs._7zz pkgs.unzip];
    } ''
      mkdir -p "$out/BankingTools"
      unzip -q ${cashflow} 'base/*'
      mv base "$out/BankingTools/Cashflow 5"
      unzip -q ${importer} 'base/*'
      mv base "$out/BankingTools/Import"
      unzip -q ${downloader} 'base/*'
      mv base "$out/BankingTools/AutoDownloader"
      7zz e ${dotnet40} netfx_Core.mzz
      7zz e -so netfx_Core.mzz _003_mscoree_dll_x86 > "$out/mscoree.dll"
    '';
  fonts = "${pkgs.corefonts}/share/fonts/truetype";
  fontsReg = pkgs.runCommand "cashflow-fonts.reg" {nativeBuildInputs = [pkgs.fontconfig];} ''
    {
      echo 'Windows Registry Editor Version 5.00'
      echo '[HKEY_LOCAL_MACHINE\Software\Microsoft\Windows NT\CurrentVersion\Fonts]'
      for font in ${fonts}/*.ttf; do
        echo "\"$(fc-scan --format '%{fullname[0]}' "$font") (TrueType)\"=\"$(basename "$font")\""
      done
    } > $out
  '';
in
  pkgs.writeShellApplication {
    name = "cashflow";
    runtimeInputs = [pkgs.wine pkgs.coreutils pkgs.util-linux];
    text = ''
      export WINEPREFIX="''${XDG_DATA_HOME:-$HOME/.local/share}/cashflow"
      export WINEDLLOVERRIDES='mscoree=n;winemenubuilder.exe='
      umask 077
      mkdir -p "$WINEPREFIX"
      exec 9>"$WINEPREFIX/setup.lock"
      if ! flock -w 10 9; then
        ${pkgs.libnotify}/bin/notify-send Cashflow "Cashflow is al geopend of wordt nog gestart."
        exit 1
      fi
      if [[ ! -e "$WINEPREFIX/dotnet48" ]]; then
        WINEDLLOVERRIDES='mscoree,winemenubuilder.exe=' wineboot -i
        winecfg -v win7
        wine ${dotnet48} /passive /norestart || {
          status=$?
          if [[ $status != $((3010 % 256)) ]]; then
            exit "$status"
          fi
          wineboot -r
        }
        winecfg -v win10
        cp ${files}/mscoree.dll "$WINEPREFIX/drive_c/windows/system32/"
        wine reg add 'HKLM\Software\Microsoft\.NETFramework' /v InstallRoot /d "C:\\windows\\Microsoft.NET\\Framework\\" /f
        wine reg add 'HKLM\Software\Invers\Banking Tools' /f
        wine reg add 'HKCU\Software\Wine\AppDefaults\BankingTools.Import.exe\DllOverrides' /v websocket /d "" /f
        wineserver -w
        touch "$WINEPREFIX/dotnet48"
      fi
      ln -sf ${fonts}/*.ttf "$WINEPREFIX/drive_c/windows/Fonts/"
      wine regedit /S "Z:${fontsReg}"
      wine reg add 'HKCU\Software\Wine\X11 Driver' /v Managed /d N /f
      if ! timeout 10 wineserver -w || ! ${wineserver}/bin/wineserver; then
        ${pkgs.libnotify}/bin/notify-send Cashflow "Sluit Cashflow en probeer het opnieuw."
        exit 1
      fi
      cd "$WINEPREFIX/drive_c/Program Files"
      ln -sfnT ${files}/BankingTools BankingTools
      cd 'BankingTools/Cashflow 5'
      wine CashflowApp.exe
      wineserver -w
    '';
  }
