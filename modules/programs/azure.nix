{
  programs.azure = {
    darwin = {
      homebrew.casks = [
        "microsoft-azure-storage-explorer"
      ];
    };

    homeManager =
      { pkgs, ... }:
      {
        home.packages = builtins.attrValues {
          inherit (pkgs)
            azure-storage-azcopy
            ;

          # Extensions must be wrapped into az via withExtensions;
          # installing them as standalone packages does nothing.
          azure-cli = pkgs.azure-cli.withExtensions (
            builtins.attrValues {
              inherit (pkgs.azure-cli-extensions)
                account
                application-insights
                azure-devops
                cdn
                containerapp
                front-door
                fzf
                log-analytics
                subscription
                webapp
                ;
            }
          );

          # TODO: Some bicep unit tests fail depending on host locale
          # Similar to (but not the same test as): https://github.com/Azure/bicep/issues/19751
          bicep = pkgs.bicep.overrideAttrs { doCheck = false; };
        };
      };
  };
}
