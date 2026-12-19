{
  lib,
  stdenvNoCC,
  ...
}:
stdenvNoCC.mkDerivation {
  pname = "solaire-homepage";
  version = "0-unstable";

  src = ./site;

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -r . $out/
    runHook postInstall
  '';

  meta = {
    description = "Static homepage for solaire.sharparam.net";
    platforms = lib.platforms.all;
  };
}
