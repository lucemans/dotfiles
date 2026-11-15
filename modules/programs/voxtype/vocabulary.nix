{
  lib,
  pkgs,
  words,
  corrections,
}:
pkgs.writeText "voxtype-vocabulary.txt" (
  lib.concatStringsSep "\n" (
    ["# Generated from programs.voxtype.vocabulary. Add personal entries with voxtype-vocab."]
    ++ words
    ++ lib.mapAttrsToList (heard: meant: "${heard} => ${meant}") corrections
  )
  + "\n"
)
