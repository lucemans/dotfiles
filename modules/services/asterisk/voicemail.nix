{
  config,
  pkgs,
  ...
}: {
  sauce.read = ["ntfy/asterisk/token"];

  sauce.secrets = {
    "asterisk/ntfy-url" = {
      owner = "asterisk";
      group = "asterisk";
    };
    "ntfy/asterisk/token" = {
      owner = "asterisk";
      group = "asterisk";
    };
    "asterisk/ntfy-topic" = {
      owner = "asterisk";
      group = "asterisk";
    };
  };

  systemd.tmpfiles.rules = [
    "d /var/spool/asterisk/missed 0750 asterisk asterisk 30d"
  ];

  system.build.voicemail = pkgs.writeShellScript "asterisk-notify-missed" ''
    set -eu
    caller="''${1:-unknown}"
    recording="''${2:-}"

    read -r url < ${config.sauce.secrets."asterisk/ntfy-url".path} || :
    read -r token < ${config.sauce.secrets."ntfy/asterisk/token".path} || :
    read -r topic < ${config.sauce.secrets."asterisk/ntfy-topic".path} || :

    if [ -s "$recording" ]; then
      set -- -H "Title: Voicemail from $caller" \
             -H "Filename: ''${recording##*/}" \
             -T "$recording"
    else
      set -- -H "Title: Missed call from $caller" \
             -d "No message left"
    fi

    printf '%s\n' "header = \"Authorization: Bearer $token\"" \
      | ${pkgs.curl}/bin/curl -K - -fsS --max-time 30 \
        -H "Tags: telephone_receiver" "$@" "''${url%/}/$topic"
  '';
}
