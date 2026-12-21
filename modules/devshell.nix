{ config, ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      devShells.default = pkgs.mkShellNoCC {
        packages = builtins.attrValues {
          inherit (pkgs)
            just
            nh
            nixos-anywhere
            oxfmt
            oxlint
            rom
            ;

          # Fixes `deploy --remote-build` with Lix, see the patch for details.
          deploy-rs = pkgs.deploy-rs.overrideAttrs (old: {
            patches = (old.patches or [ ]) ++ [ ../patches/deploy-rs/lix-remote-build.patch ];
          });

          tack = config.flake-file.tack.package pkgs;
          write-lock = config.flake-file.apps.write-lock pkgs;
        };
      };
    };
}
