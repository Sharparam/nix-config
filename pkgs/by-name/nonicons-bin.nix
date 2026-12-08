{
  lib,
  stdenv,
  fetchurl,
  ...
}:
let
  # Fetched on 2026-12-08T12:05:00+01:00
  url = "https://github.com/ya2s/nonicons/raw/a7d49eef27d1143b03a4eeb33859f411b9e93490/dist/nonicons.ttf";
in
stdenv.mkDerivation {
  pname = "nonicons-bin";
  version = "0-unstable-2026-03-12";

  src = fetchurl {
    inherit url;
    sha256 = "sha256-C1GGPViiVjDb/cMwSJIv2zQnJfQpbUVe6DTyjhOHJiU=";
  };

  dontUnpack = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/fonts/TTF/nonicons
    cp $src $out/share/fonts/TTF/nonicons
    runHook postInstall
  '';

  meta = {
    homepage = "https://github.com/ya2s/nonicons";
    description = "nonicons font (binary package)";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
  };
}
