{ config, ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      devShells.default = pkgs.mkShellNoCC {
        packages = builtins.attrValues {
          inherit (pkgs)
            deploy-rs
            just
            nh
            nixos-anywhere
            oxfmt
            oxlint
            rom
            ;

          tack = config.flake-file.tack.package pkgs;
          write-lock = config.flake-file.apps.write-lock pkgs;
        };
      };
    };
}
