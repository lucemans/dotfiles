{
  config,
  lib,
  haru_phone,
  ...
}: let
  allowedForeignPrefixes = [];

  maxConcurrentCalls = 2;
  maxCallsPerHour = 20;
  epvpnMaxConcurrentCalls = 2;
  epvpnNameLength = 24;

  dutchPatterns = [
    "_+31[1-57]XXXXXXXX"
    "_+316[1-58]XXXXXXX"
    "_+318[4578]XXXXXXX"
  ];

  foreignPatterns = prefix:
    map (n: "_+${prefix}${lib.concatStrings (lib.replicate n "X")}") (lib.range 4 (15 - lib.stringLength prefix));

  allowedPatterns = dutchPatterns ++ lib.concatMap foreignPatterns allowedForeignPrefixes;
in {
  sops.secrets = {
    asterisk_p0_number = {
      owner = "asterisk";
      group = "asterisk";
    };
    asterisk_p1_number = {
      owner = "asterisk";
      group = "asterisk";
    };
    asterisk_p2_number = {
      owner = "asterisk";
      group = "asterisk";
    };
  };

  sops.templates.asterisk-numbers = {
    owner = "asterisk";
    group = "asterisk";
    mode = "0400";
    content = ''
      [globals]
      P0_NUMBER=${config.sops.placeholder.asterisk_p0_number}
      P1_NUMBER=${config.sops.placeholder.asterisk_p1_number}
      P2_NUMBER=${config.sops.placeholder.asterisk_p2_number}
    '';
  };

  services.asterisk.confFiles."extensions.conf" = ''
    #include "${config.sops.templates.asterisk-numbers.path}"

    [from-trunk]
    exten => _+X.,1,NoOp(Incoming ''${EXTEN} from ''${CALLERID(num)})
    same => n,Set(CALLERID(num)=''${FILTER(+0-9,''${CALLERID(num)})})
    same => n,Gosub(cid-national,''${CALLERID(num)},1)
    same => n,Set(FROM=''${CALLERID(num)})
    same => n,Answer()
    same => n,Playback(hello-world)
    same => n,Dial(PJSIP/1001&PJSIP/1002,25,m(default)i)
    same => n,GotoIf($["''${DIALSTATUS}"="ANSWER"]?done)
    same => n,Set(CALLERID(num)=+''${P0_NUMBER})
    same => n,Dial(PJSIP/''${P1_NUMBER}@trunk&PJSIP/''${P2_NUMBER}@trunk,45,m(default))
    same => n,GotoIf($["''${DIALSTATUS}"="ANSWER"]?done)
    same => n,Gosub(missed-call,s,1)
    same => n,Hangup()
    same => n(done),Hangup()

    include => missed-call-hangup

    [missed-call]
    include => missed-call-hangup
    exten => s,1,Playback(vm-nobodyavail)
    same => n,Set(RECORDING=/var/spool/asterisk/missed/''${ARG1}''${UNIQUEID}.wav)
    same => n,Record(''${RECORDING},5,120,k)
    same => n,Return()

    [missed-call-hangup]
    exten => h,1,GotoIf($["''${DIALSTATUS}"="ANSWER"]?done)
    same => n,TrySystem(${config.system.build.voicemail} "''${FROM}" "''${RECORDING}")
    same => n(done),NoOp()

    [cid-national]
    exten => _+31X.,1,Set(CALLERID(num)=0''${EXTEN:3})
    same => n,Set(CALLERID(name)=''${CALLERID(num)})
    same => n,Return()
    exten => _+X.,1,Set(CALLERID(num)=00''${EXTEN:1})
    same => n,Set(CALLERID(name)=''${CALLERID(num)})
    same => n,Return()
    exten => _.,1,Return()

    [from-internal]
    exten => 100,1,Answer()
    same => n,Wait(1)
    same => n,MusicOnHold(default,20)
    same => n,Hangup()
    exten => 1001,1,Dial(PJSIP/1001,30,m)
    same => n,Hangup()
    exten => 1002,1,Dial(PJSIP/1002,30,m)
    same => n,Hangup()
    exten => 4278,1,Answer()
    same => n,AudioSocket(''${UUID()},${haru_phone})
    same => n,Hangup()

    exten => _0X.,1,Goto(trunk-out,+31''${EXTEN:1},1)
    exten => _00X.,1,Goto(trunk-out,+''${EXTEN:2},1)
    exten => _+X.,1,Goto(trunk-out,''${EXTEN},1)
    exten => _9X.,1,Goto(epvpn-out,''${EXTEN:1},1)

    [trunk-out]
    exten => _+.,1,Goto(trunk-dial,''${EXTEN},refused)
    ${lib.concatMapStringsSep "\n" (pattern: "exten => ${pattern},1,Goto(trunk-dial,\${EXTEN},1)") allowedPatterns}

    [trunk-dial]
    exten => _+.,1,GotoIf($[''${REGEX("^[+][0-9]+$" ''${EXTEN})}=1]?:refused)
    same => n,Set(GROUP()=trunk-out)
    same => n,GotoIf($[''${GROUP_COUNT(trunk-out)}<=${toString maxConcurrentCalls}]?:busy)
    same => n,GotoIf($[''${LOCK(trunk-out)}=1]?:limited)
    same => n,Set(HOUR=''${STRFTIME(''${EPOCH},,%Y%m%d%H)})
    same => n,GotoIf($["''${DB(trunk-out/hour)}"="''${HOUR}"]?count)
    same => n,Set(DB(trunk-out/calls)=0)
    same => n,Set(DB(trunk-out/hour)=''${HOUR})
    same => n,GotoIf($["''${DB(trunk-out/hour)}"="''${HOUR}"]?:unlock)
    same => n(count),Set(CALLS=$[''${DB(trunk-out/calls)}+1])
    same => n,GotoIf($[''${CALLS}<=${toString maxCallsPerHour}]?:unlock)
    same => n,Set(DB(trunk-out/calls)=''${CALLS})
    same => n,GotoIf($[''${DB(trunk-out/calls)}=''${CALLS}]?:unlock)
    same => n,Set(UNLOCKED=''${UNLOCK(trunk-out)})
    same => n,NoOp(Outbound ''${EXTEN})
    same => n,Set(CALLERID(num)=+''${P0_NUMBER})
    same => n,Dial(PJSIP/''${EXTEN}@trunk,60)
    same => n,NoOp(DIALSTATUS=''${DIALSTATUS} HANGUPCAUSE=''${HANGUPCAUSE})
    same => n,Hangup()
    same => n(refused),Log(WARNING,Outbound call to ''${EXTEN} refused for ''${CALLERID(num)} on ''${CHANNEL})
    same => n,Set(CDR(userfield)=refused)
    same => n,Answer()
    same => n,Playback(ss-noservice)
    same => n,Hangup()
    same => n(busy),Log(WARNING,Outbound call to ''${EXTEN} refused for ''${CALLERID(num)}, ${toString maxConcurrentCalls} calls active)
    same => n,Set(CDR(userfield)=busy)
    same => n,Busy(3)
    same => n(unlock),Set(UNLOCKED=''${UNLOCK(trunk-out)})
    same => n(limited),Log(WARNING,Outbound call to ''${EXTEN} refused for ''${CALLERID(num)}, ${toString maxCallsPerHour} calls this hour or the counter failed)
    same => n,Set(CDR(userfield)=rate-limited)
    same => n,Congestion(3)

    [from-epvpn]
    include => missed-call-hangup
    exten => _X.,1,Set(GROUP()=epvpn-in)
    same => n,GotoIf($[''${GROUP_COUNT(epvpn-in)}>${toString epvpnMaxConcurrentCalls}]?epvpn-busy,s,1)
    same => n,Set(CALLER=''${FILTER(0-9,''${CALLERID(num)})})
    same => n,Set(FROM=epvpn ''${CALLER})
    same => n,Set(CNAME=''${TRIM(''${FILTER(A-Za-z0-9 ._\-,''${CALLERID(name)})})})
    same => n,Set(CALLERID(name)=EP-''${IF($[''${LEN(''${CNAME})}=0]?''${CALLER}:''${CNAME:0:${toString epvpnNameLength}})})
    same => n,Set(CALLERID(num)=9''${CALLER})
    same => n,Dial(PJSIP/1001&PJSIP/1002,25,i)
    same => n,GotoIf($["''${DIALSTATUS}"="ANSWER"]?done)
    same => n,Answer()
    same => n,Gosub(missed-call,s,1(epvpn-''${CALLER}-))
    same => n(done),Hangup()

    ; a context of its own, from-epvpn has the h step that sends a missed call notice
    [epvpn-busy]
    exten => s,1,Set(CDR(userfield)=epvpn-busy)
    same => n,Busy(3)

    [epvpn-out]
    exten => _X.,1,GotoIf($[''${REGEX("^[0-9]+$" ''${EXTEN})}=1]?:refused)
    same => n,Dial(PJSIP/''${EXTEN}@epvpn,60,i)
    same => n,NoOp(DIALSTATUS=''${DIALSTATUS} HANGUPCAUSE=''${HANGUPCAUSE})
    same => n,Hangup()
    same => n(refused),Log(WARNING,EPVPN call to ''${EXTEN} refused for ''${CALLERID(num)} on ''${CHANNEL})
    same => n,Answer()
    same => n,Playback(ss-noservice)
    same => n,Hangup()
  '';
}
