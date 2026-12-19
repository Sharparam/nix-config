{
  lib,
  stdenvNoCC,
  ...
}:
stdenvNoCC.mkDerivation {
  pname = "solaire-tracker-site";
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
    description = "Static site for tracker.sharparam.com";
    platforms = lib.platforms.all;
  };
}
