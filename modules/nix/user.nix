{ den, lib, ... }:
let
  # Since den v0.20, a user's host-class content stays with the user unless a
  # delivery names the host, so these provide the setting to the user's host
  # explicitly. Inert for standalone homes, which have no host to deliver to.
  nixSettingForUser =
    name: setting:
    den.lib.policy.mkPolicy name (
      {
        host,
        user,
        home ? null,
        ...
      }:
      lib.optional (host ? class && home == null) (
        den.lib.policy.provide {
          inherit (host) class;
          module.nix.settings.${setting} = [ user.userName ];
          receiver = host;
        }
      )
    );
in
{
  den.aspects = {
    nix-allowed-user.includes = [ (nixSettingForUser "nix-allowed-user" "allowed-users") ];

    nix-trusted-user.includes = [ (nixSettingForUser "nix-trusted-user" "trusted-users") ];
  };
}
