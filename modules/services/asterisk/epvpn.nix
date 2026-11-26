{
  config,
  lib,
  ...
}: let
  proxy = "hg4.eventphone.de";

  # What hg4.eventphone.de resolves to. The identify, the ACL, the firewall and fail2ban need the address, so update it when the name moves.
  epvpn_nets = [
    "212.12.51.200/32"
  ];
in {
  _module.args = {inherit epvpn_nets;};

  sauce.secrets = {
    "asterisk/epvpn-extension" = {
      owner = "asterisk";
      group = "asterisk";
    };
    "asterisk/epvpn-password" = {
      owner = "asterisk";
      group = "asterisk";
    };
  };

  sauce.templates.asterisk-epvpn = {
    owner = "asterisk";
    group = "asterisk";
    mode = "0400";
    content = ''
      [epvpn-auth]
      type=auth
      auth_type=userpass
      username=${config.sauce.placeholder."asterisk/epvpn-extension"}
      password=${config.sauce.placeholder."asterisk/epvpn-password"}

      [epvpn-registration]
      type=registration
      transport=transport-tls
      outbound_auth=epvpn-auth
      server_uri=sip:${proxy}:5061
      client_uri=sip:${config.sauce.placeholder."asterisk/epvpn-extension"}@${proxy}
      contact_user=${config.sauce.placeholder."asterisk/epvpn-extension"}
      expiration=120
      retry_interval=60
      forbidden_retry_interval=600
      ; Asterisk gives up for good after max_retries failures, the default of 10 is ten minutes of outage
      max_retries=1000000

      [epvpn-aor]
      type=aor
      contact=sip:${proxy}:5061
      qualify_frequency=60
      qualify_timeout=5

      [epvpn]
      type=endpoint
      transport=transport-tls
      context=from-epvpn
      aors=epvpn-aor
      outbound_auth=epvpn-auth
      identify_by=ip
      from_user=${config.sauce.placeholder."asterisk/epvpn-extension"}
      from_domain=${proxy}
      deny=0.0.0.0/0
      ${lib.concatMapStringsSep "\n" (net: "permit=${net}") epvpn_nets}
      disallow=all
      allow=ulaw
      allow=alaw
      media_encryption=sdes
      media_encryption_optimistic=yes
      direct_media=no
      allow_transfer=no
      rtp_symmetric=yes
      force_rport=yes
      rewrite_contact=yes
      rtp_timeout=60
      rtp_timeout_hold=300

      [epvpn-identify]
      type=identify
      endpoint=epvpn
      ${lib.concatMapStringsSep "\n" (net: "match=${net}") epvpn_nets}
    '';
  };
}
