{
  # sharparam's workstation secrets (Nix access tokens, 1Password IDs, YubiKey
  # age identities). Not part of the user by default: hosts opt in through
  # `den.aspects.sharparam.provides.<host>.includes`, e.g. hosts/sif/sharparam.
  den.aspects.sharparam.provides.secrets = {
    homeManager = { config, ... }: {
      sops.secrets = {
        nix-access-tokens = {
          sopsFile = ./secrets.yaml;
          mode = "0400";
        };
        op-a-family-id.sopsFile = ./secrets.yaml;
        op-a-family-v-private-id.sopsFile = ./secrets.yaml;
        op-a-work-id.sopsFile = ./secrets.yaml;
        op-a-work-v-employee-id.sopsFile = ./secrets.yaml;

        ssh-host-siegward = {
          path = "${config.home.homeDirectory}/.ssh/config.d/10-siegward";
        };
        ssh-hosts-sol = {
          path = "${config.home.homeDirectory}/.ssh/config.d/99-sol";
        };
      };
    };
  };
}
