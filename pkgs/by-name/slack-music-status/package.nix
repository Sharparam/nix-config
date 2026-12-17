{
  coreutils,
  curl,
  lib,
  jq,
  writeShellApplication,
  ...
}:
writeShellApplication {
  name = "slack-music-status";
  text = builtins.readFile ./script.sh;

  runtimeInputs = [
    coreutils
    curl
    jq
  ];

  meta = {
    homepage = "https://github.com/Sharparam/nix-config";
    description = "Update Slack status based on ListenBrainz status";
    license = lib.licenses.eupl12;
    platforms = lib.platforms.all;
  };
}
