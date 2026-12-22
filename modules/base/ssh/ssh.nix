{ __findFile, lib, ... }:
let
  authKeysModule = authorizedKeys: {
    homeManager =
      { config, ... }:
      {
        home.file.".ssh/authorized_keys.hm-init" = {
          text = lib.join "\n" (
            [
              "# DO NOT EDIT"
              "# This file is managed by Home Manager"
              "# Any manual changes to this file will be overwritten"
            ]
            ++ authorizedKeys
          );
          onChange =
            let
              homeDir = config.home.homeDirectory;
              source = "${homeDir}/.ssh/authorized_keys.hm-init";
              target = "${homeDir}/.ssh/authorized_keys";
            in
            ''
              rm --verbose --force "${target}"
              cp --verbose "${source}" "${target}"
              chmod --verbose 400 "${target}"
              rm --verbose --force "${source}"
            '';
        };
      };
  };

  # On real hosts the OS owns authorized_keys: NixOS and nix-darwin write them
  # outside the home directory (e.g. /etc/ssh/authorized_keys.d/<user>), so
  # they work before Home Manager activates, for users without Home Manager,
  # and for `pam_ssh_agent_auth`, which ignores files the user can write to.
  #
  # A standalone `user@host` home also binds host/user (den >= 0.19), but its
  # user is a synthetic record without our schema fields. Only real hosts have
  # a class; standalone homes are handled by `home` below.
  userHost =
    { host, user }:
    if host ? class then { user.openssh.authorizedKeys.keys = user.ssh.authorizedKeys; } else { };

  tailnet = "rohu-gentoo.ts.net";

  # Hosts to forward the SSH agent to when connecting with `tailscale ssh`.
  # Root on these hosts can use the agent while connected.
  tailscaleServers = [
    "radahn"
    "solaire"
  ];

  # `tailscale ssh` passes the MagicDNS name with a trailing dot, and ssh
  # matches `Host` patterns literally, so both forms are needed.
  tailscaleHostRule =
    hosts: "Host " + lib.concatMapStringsSep " " (host: "${host}.${tailnet} ${host}.${tailnet}.") hosts;

  # Standalone homes (non-NixOS machines) have no OS module to do it for them.
  home = { home }: authKeysModule home.ssh.authorizedKeys;
in
{
  den.aspects.ssh = {
    # Usable on its own by users that don't get <base>, e.g. `deploy`.
    provides.authorized-keys.includes = [
      userHost
      home
    ];

    includes = [
      <ssh/authorized-keys>
    ];

    nixos = {
      programs = {
        ssh = {
          # Only supported on NixOS
          startAgent = lib.mkDefault false;
        };
      };
    };

    homeManager =
      { lib, pkgs, ... }:
      let
        inherit (lib.hm.dag) entryAfter entryBefore entryBetween;
      in
      {
        home.activation.createSshHomeDir = entryBetween [ "linkGeneration" ] [ "writeBoundary" ] ''
          run mkdir $VERBOSE_ARG -m700 -p "$HOME/.ssh"
          run mkdir $VERBOSE_ARG -m700 -p "$HOME/.ssh/control"
          run mkdir $VERBOSE_ARG -m700 -p "$HOME/.ssh/config.d"
        '';

        programs.ssh = {
          enable = true;
          enableDefaultConfig = false;
          includes = [
            "~/.ssh/config.d/*"
            "~/.ssh/config.local"
          ];
          settings = {
            "*" = {
              AddKeysToAgent = false;
              Compression = false;
              ControlMaster = "auto";
              ControlPath = "~/.ssh/control/%r@%h:%p";
              ControlPersist = "5m";
              ForwardAgent = false;
              HashKnownHosts = false;
              # Post-quantum key exchange first. OpenSSH >= 10.0 already does
              # this, but macOS' /etc/ssh/crypto.conf puts classical
              # ecdh-sha2-nistp256 ahead of it.
              KexAlgorithms = "^mlkem768x25519-sha256";
              ServerAliveCountMax = 3;
              ServerAliveInterval = 0;
              # see ./known-hosts.nix
              UserKnownHostsFile = "~/.ssh/known_hosts ~/.ssh/known_hosts.managed";
            };
            servers = entryAfter [ "*" ] {
              header = "Host solaire shanalotte radahn";
              Hostname = "%h.sharparam.net";
              User = "sharparam";
              ForwardAgent = true;
              PasswordAuthentication = false;
              VerifyHostKeyDNS = true;
            };
            # `tailscale ssh <host>` rewrites the host to its MagicDNS name, so
            # the "servers" block doesn't match. The agent is needed for sudo
            # (`pam_ssh_agent_auth`).
            servers-tailscale = entryAfter [ "servers" ] {
              header = tailscaleHostRule tailscaleServers;
              User = "sharparam";
              ForwardAgent = true;
            };
            # Place before "servers" in order to override `VerifyHostKeyDNS`
            solaire = entryBefore [ "servers" ] {
              HostKeyAlgorithms = "^ssh-mldsa44-ed25519";
              # SSHFP has no support for mldsa44 yet
              VerifyHostKeyDNS = false;
            };
            shanalotte = entryAfter [ "servers" ] {
              Port = 987;
            };
            radahn = entryAfter [ "servers" ] {
              Port = 987;
            };
            ranni = {
              header = "Host ranni ranni.home.sharparam.net ranni.${tailnet} ranni.${tailnet}.";
              User = "deck";
            };
            seedbox = {
              Hostname = "ds16999.seedhost.eu";
              Port = 22;
            };
            aur = {
              Hostname = "aur.archlinux.org";
              User = "aur";
            };
            github = {
              header = "Host github gh";
              Hostname = "github.com";
              User = "git";
              PasswordAuthentication = false;
            };
          };
        };
      };
  };
}
