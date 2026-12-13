# Extra substituters that don't fit in a specific file
let
  substituters = [
    "https://cache.numtide.com"
    "https://crane.cachix.org"
    "https://nix-community.cachix.org"
    "https://sharparam.cachix.org"
  ];

  trusted-public-keys = [
    "crane.cachix.org-1:8Scfpmn9w+hGdXH/Q9tTLiYAE/2dnJYRJP7kl80GuRk="
    "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    "sharparam.cachix.org-1:rHNQPQkocjfN4WGu4bVo9w6LXIrwURv7x0oPLOdllc0="
  ];

  extra-home-substituters = [
    "https://cache.nixos.org"
  ];

  extra-home-trusted-public-keys = [
    "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
  ];

  nix.settings = {
    inherit substituters trusted-public-keys;
  };

  homeSettings = {
    substituters = substituters ++ extra-home-substituters;
    trusted-public-keys = trusted-public-keys ++ extra-home-trusted-public-keys;
  };
in
{
  den.default = {
    os = {
      inherit nix;
    };

    homeManager = {
      nix = {
        settings = homeSettings;
      };
    };
  };
}
