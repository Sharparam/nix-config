{
  outputs =
    { self, ... }@args:
    import ./. {
      tackOverrides = args.tackOverrides or { };
      flakeSelf = self;
    };

  nixConfig = {
    extra-substituters = [
      "https://cache.lix.systems"
      "https://cache.manic.systems"
      "https://cache.numtide.com"
      "https://claude-code.cachix.org"
      "https://crane.cachix.org"
      "https://devenv.cachix.org"
      "https://nix-community.cachix.org"
      "https://nvf.cachix.org"
      "https://sharparam.cachix.org"
    ];

    extra-trusted-public-keys = [
      "cache.lix.systems:aBnZUw8zA7H35Cz2RyKFVs3H4PlGTLawyY5KRbvJR8o="
      "cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s="
      "claude-code.cachix.org-1:YeXf2aNu7UTX8Vwrze0za1WEDS+4DuI2kVeWEE4fsRk="
      "crane.cachix.org-1:8Scfpmn9w+hGdXH/Q9tTLiYAE/2dnJYRJP7kl80GuRk="
      "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "nvf.cachix.org-1:GMQWiUhZ6ux9D5CvFFMwnc2nFrUHTeGaXRlVBXo+naI="
      "sharparam.cachix.org-1:rHNQPQkocjfN4WGu4bVo9w6LXIrwURv7x0oPLOdllc0="
    ];
  };
}
