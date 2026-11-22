{
  lib,
  fetchFromGitHub,
  cmake,
  ninja,
  autoAddDriverRunpath,
  cudaPackages,
}:
cudaPackages.backendStdenv.mkDerivation {
  pname = "speech-cpp";
  version = "0.11.0";

  src = import ./source.nix {inherit fetchFromGitHub;};

  nativeBuildInputs = [
    cmake
    ninja
    cudaPackages.cuda_nvcc
    autoAddDriverRunpath
  ];

  buildInputs = with cudaPackages; [
    cccl
    cuda_cudart
    libcublas
  ];

  cmakeFlags = [
    (lib.cmakeFeature "CMAKE_BUILD_TYPE" "Release")
    (lib.cmakeBool "GGML_CUDA" true)
    (lib.cmakeBool "GGML_NATIVE" false)
    (lib.cmakeFeature "CMAKE_CUDA_ARCHITECTURES" cudaPackages.flags.cmakeCudaArchitecturesString)
  ];

  ninjaFlags = ["speech-cli"];

  installPhase = ''
    runHook preInstall
    install -Dm755 speech $out/bin/speech
    runHook postInstall
  '';

  meta = {
    description = "speech.cpp, ggml speech runtime with an OpenAI audio server and the Haru dialogue model, on CUDA";
    homepage = "https://github.com/nyosegawa/speech.cpp";
    license = lib.licenses.mit;
    mainProgram = "speech";
    platforms = ["x86_64-linux"];
  };
}
