{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  shaderc,
  vulkan-headers,
  vulkan-loader,
}:
stdenv.mkDerivation {
  pname = "speech-cpp";
  version = "0.11.0";

  src = import ./source.nix {inherit fetchFromGitHub;};

  nativeBuildInputs = [
    cmake
    ninja
    shaderc
  ];

  buildInputs = [
    vulkan-headers
    vulkan-loader
  ];

  cmakeFlags = [
    (lib.cmakeFeature "CMAKE_BUILD_TYPE" "Release")
    (lib.cmakeBool "GGML_VULKAN" true)
    (lib.cmakeBool "GGML_NATIVE" false)
  ];

  ninjaFlags = ["speech-cli"];

  installPhase = ''
    runHook preInstall
    install -Dm755 speech $out/bin/speech
    runHook postInstall
  '';

  meta = {
    description = "speech.cpp, ggml speech runtime with an OpenAI audio server and the Haru dialogue model, on Vulkan";
    homepage = "https://github.com/nyosegawa/speech.cpp";
    license = lib.licenses.mit;
    mainProgram = "speech";
    platforms = ["x86_64-linux"];
  };
}
