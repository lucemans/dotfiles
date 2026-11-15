{
  pkgs,
  lib,
  ...
}: let
  # pipewire 1.6.8 segfaults on Audio/Source/Virtual, so Audio/Source is used.
  loopback = lib.concatStringsSep " " [
    "${pkgs.pipewire}/bin/pw-loopback"
    "-c 1 -m '[ MONO ]'"
    "--capture-props='media.class=Audio/Sink node.name=tts_mic_sink node.description=\"TTS Speech Sink\"'"
    "--playback-props='media.class=Audio/Source node.name=tts_mic node.description=\"TTS Microphone\"'"
  ];
in {
  systemd.user.services.tts-mic = {
    description = "TTS virtual microphone";
    after = ["pipewire.service"];
    bindsTo = ["pipewire.service"];
    wantedBy = ["pipewire.service"];
    serviceConfig = {
      ExecStart = loopback;
      Restart = "on-failure";
      RestartSec = 2;
    };
  };
}
