{ inputs, lib, ... }:
{
  imports = [
    inputs.treefmt-nix.flakeModule
  ];

  flake-file.inputs.treefmt-nix = {
    url = lib.mkDefault "github:numtide/treefmt-nix";
    inputs.nixpkgs.follows = lib.mkDefault "nixpkgs";
  };

  perSystem =
    { self', ... }:
    {
      packages.fmt = self'.formatter;
      treefmt = {
        programs = {
          nixfmt.enable = true;
          deadnix = {
            # Removing unused variables/parameters will break certain den patterns
            enable = false;
            no-underscore = true;
          };
          statix.enable = true;
          # nixf-diagnose.enable = true;

          # biome = {
          #   enable = true;
          #   settings = {
          #     formatter = {
          #       useEditorconfig = true;
          #     };
          #   };
          # };
          # jsonfmt.enable = true;
          just.enable = true;
          oxfmt.enable = true;
          # prettier = {
          #   enable = true;
          #   settings = {
          #     editorconfig = true;
          #   };
          # };
          shellcheck.enable = true;
          shfmt = {
            enable = true;
          };
          stylua.enable = true;
          # yamlfmt.enable = true;
        };
        settings = {
          on-unmatched = "fatal";
          excludes = [
            # dotfiles submodule
            "dotfiles/*"

            ".editorconfig"
            #   "*/.editorconfig"
            #   "*/.envrc"

            # Git
            "*/.git-blame-ignore-revs"
            "*/.gitattributes"
            "*/.gitconfig"
            "*/.gitignore"
            "*/.gitmodules"

            # Repo
            "*/CODEOWNERS"
            "*/LICENSE"
            #   "*/FUNDING.yml"

            "*.txt"
            "*.md"
            "*.mdx"

            # Generic config files
            "*.conf"
            "*.toml"

            # Shell
            ".shellcheckrc"
            "*.zsh"

            # Nix
            "flake.nix"
            "*/flake.lock"
            "dev/*"
            "docs/*"

            # Tack
            ".tack/*"

            # Age
            "*.age"
            "*/age_host_recipient"

            # GPG/PGP
            "*.asc"
            "*.pub"

            # Web stuff
            "*.astro"

            # KDL
            "*.kdl"

            # Rune
            "*.rn"

            # Images
            "*.png"
            "*.jpg"
            "*.jpeg"
            "*.svg"
            "*.webp"
            "*.ico"

            # Fonts
            "*.eot"
            "*.fon"
            "*.otf"
            "*.pfb"
            "*.ttc"
            "*.ttf"
            "*.woff"
            "*.woff2"

            # Binary files
            "*.torrent"

            # Ignore legacy site files
            "pkgs/by-name/solaire/flame/site/*"

            # Various non-formattable files in the module tree
            "modules/base/compose/xcompose"
            "modules/base/vim/vimrc"
            "modules/defaults/editorconfig/editorconfig"

            # False negatives in statusline script
            "modules/programs/ai/claude/statusline-command.sh"
          ];
        };
      };
    };
}
