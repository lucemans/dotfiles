{
  pkgs,
  voxtype,
}: let
  upstream = voxtype.packages.${pkgs.stdenv.hostPlatform.system};
  upstreamPkgs = import voxtype.inputs.nixpkgs {system = pkgs.stdenv.hostPlatform.system;};
  patch = builtins.path {
    path = ./live-preview.patch;
    name = "voxtype-live-preview.patch";
  };
  patched = package:
    package.overrideAttrs (old: {
      patches = (old.patches or []) ++ [patch];
      env =
        (old.env or {})
        // {
          CARGO_PROFILE_RELEASE_LTO = "thin";
          CARGO_PROFILE_RELEASE_CODEGEN_UNITS = "16";
        };
    });
  vocab = pkgs.writeShellApplication {
    name = "voxtype-vocab";
    runtimeInputs = with pkgs; [coreutils gawk];
    text = builtins.readFile ./vocab.sh;
  };
in {
  daemon = upstream.default.overrideAttrs (_: {
    paths = [(patched upstream.voxtype-unwrapped)];
  });
  osd = (patched upstream.osd-gtk4).overrideAttrs (old: {
    buildInputs = (old.buildInputs or []) ++ (with upstreamPkgs; [gtk4 cairo pango gdk-pixbuf graphene glib]);
  });

  inherit vocab;

  vocabTests = pkgs.runCommand "voxtype-vocab-tests" {nativeBuildInputs = [vocab pkgs.diffutils];} ''
    export HOME=$TMPDIR VOXTYPE_VOCABULARY=$TMPDIR/vocabulary.txt

    voxtype-vocab add Nextcloud kubectl
    voxtype-vocab fix "next cloud" Nextcloud
    voxtype-vocab fix "Next Cloud" Nextcloud
    voxtype-vocab add kubectl
    voxtype-vocab remove KUBECTL
    voxtype-vocab fix "vox type" Voxtype
    printf '%s\n' 'Nextcloud' 'Next Cloud => Nextcloud' 'vox type => Voxtype' > expected
    diff expected "$VOXTYPE_VOCABULARY"

    if voxtype-vocab add 'a => b' 2>/dev/null; then echo 'accepted an entry containing =>' >&2; exit 1; fi
    diff expected "$VOXTYPE_VOCABULARY"
    touch $out
  '';
}
