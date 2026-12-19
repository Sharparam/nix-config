{ __findFile, ... }:
{
  den.aspects.solaire = {
    includes = [
      # No need to provide to users, which only has the tray module
      <programs/tailscale>
    ];
  };
}
