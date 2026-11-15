{fetchFromGitHub}:
# v0.2.0 returns an empty transcript where e680fc3 does not; upstream #46 is the likely fix.
fetchFromGitHub {
  owner = "NVIDIA";
  repo = "NeMo-Speech.cpp";
  rev = "e680fc30ac7404ba3acd58532f713becf8625894";
  hash = "sha256-jRzV5nfRdjDFrUDX+fskS3IuTS1ALAnBc/w+wKv/qrU=";
}
