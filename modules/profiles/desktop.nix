{ __findFile, ... }:
let
  # Aspects included on both host and user
  shared = [
    <catppuccin>
    <fonts>

    <programs/_1password>
    <programs/borg>
    <programs/discord>
    <programs/ffmpeg>
    <programs/ghostty>
    <programs/imagemagick>
    <programs/kde-connect>
    <programs/music-assistant-desktop>
    <programs/signal>
    <programs/spotify>
    <programs/tailscale>
    <programs/telegram>
  ];
in
{
  den.aspects.desktop = {
    includes = shared ++ [
      <audio>
    ];

    provides.to-users.includes = shared;
  };
}
