{ __findFile, inputs, ... }:
{
  den.hosts.x86_64-linux.nixos = {
    users = {
      root = { };
      sharparam = { };
    };
  };

  den.aspects.nixos = {
    includes = [
      <base>
      <networking/networkmanager>
      <catppuccin>
      (<den/tty-autologin> "sharparam")
    ];

    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = [
          pkgs.hello
          pkgs.dconf
        ];
        boot.loader.grub.enable = false;
        # Placeholder to make `nix flake check` pass
        fileSystems."/" = {
          device = "/dev/fake";
          fsType = "ext4";
        };

        users.users.root.initialPassword = "root";
        users.users.sharparam.initialPassword = "sharparam";
      };

    homeManager =
      { pkgs, ... }:
      {
        home.packages = [ pkgs.vim ];
      };

    provides.to-users = {
      includes = [
        <catppuccin>
      ];

      homeManager = {
        programs.radicle.enable = false;
        services.radicle.node.enable = false;
      };
    };
  };

  perSystem =
    { pkgs, ... }:
    {
      packages.vm = pkgs.writeShellApplication {
        name = "vm";
        text =
          let
            host = inputs.self.nixosConfigurations.nixos.config;
          in
          ''
            ${host.system.build.vm}/bin/run-${host.networking.hostName}-vm "$@"
          '';
      };
    };
}
