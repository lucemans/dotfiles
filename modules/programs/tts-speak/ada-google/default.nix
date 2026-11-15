pkgs: keyFile: let
  effects = pkgs.writers.writePython3Bin "ada-effects" {
    libraries = [pkgs.python3Packages.numpy];
    flakeIgnore = ["E501"];
  } (builtins.readFile ./effects.py);
in
  pkgs.writeShellApplication {
    name = "ada-google-speak";
    runtimeInputs = [pkgs.coreutils pkgs.curl pkgs.jq effects];
    text = ''
      target=$1
      scratch=$(mktemp -d)
      trap 'rm -rf "$scratch"' EXIT

      umask 077
      printf 'header = "X-Goog-Api-Key: %s"\n' "$(cat ${keyFile})" > "$scratch/curl.conf"

      jq -Rs '{
        input: {text: .},
        voice: {languageCode: "en-US", name: "en-US-Wavenet-C"},
        audioConfig: {audioEncoding: "LINEAR16"}
      }' \
        | curl --silent --show-error --fail \
            --config "$scratch/curl.conf" \
            --header "Content-Type: application/json" \
            --data @- \
            https://texttospeech.googleapis.com/v1/text:synthesize \
        | jq -r .audioContent \
        | base64 --decode \
        | ada-effects > "$target"
    '';
  }
