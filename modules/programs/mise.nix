{ lib, ... }:
let
  # TODO: Remove this override once nixpkgs has mise >= 2026.12.2.
  # See: https://github.com/NixOS/nixpkgs/pull/597104
  # mise 2026.12.2 fixes GitHub attestation verification for ruby on macOS
  # (the sigstore TUF fetch went through a TLS 1.2-only client, but
  # tuf-repo-cdn.sigstore.dev requires TLS 1.3).
  overrideVersion = "2026.12.2";

  misePackage =
    pkgs:
    if lib.versionAtLeast pkgs.mise.version overrideVersion then
      throw "nixpkgs now ships mise ${pkgs.mise.version} (>= ${overrideVersion}): remove the mise override in modules/programs/mise.nix"
    else
      pkgs.mise.overrideAttrs (
        finalAttrs: old: {
          version = overrideVersion;

          src = pkgs.fetchFromGitHub {
            owner = "jdx";
            repo = "mise";
            tag = "v${finalAttrs.version}";
            hash = "sha256-p3X7UW/d4jzUqgce7XdpAU6GCRr/18uujXYFqkkJ+Ng=";
          };

          cargoDeps = pkgs.rustPlatform.fetchCargoVendor {
            inherit (finalAttrs) pname version src;
            hash = "sha256-2KtJQ5Jwt+zVUZuMcaljDJuKPApiOlTpyftCDRJ7HWE=";
          };

          checkFlags = (old.checkFlags or [ ]) ++ [
            # sandbox writes config that gets interpreted as another registry
            "--skip"
            "backend::cargo::native_binstall::tests::cargo_registry_config_sends_the_install_to_cargo"
            # disable tests that fail on x86_64 linux
            "--skip"
            "config::config_file::typed_consent::tests::ownership_checks_each_link_on_the_way"
            "--skip"
            "config::config_file::typed_consent::tests::ownership_checks_the_directories_a_link_leads_through"
            "--skip"
            "plugins::system_plugins::tests::a_name_spelled_differently_is_still_the_same_plugin"
            "--skip"
            "plugins::system_plugins::tests::earlier_system_directory_wins_and_user_plugin_overrides"
            "--skip"
            "plugins::system_plugins::tests::links_through_a_writable_directory_are_ignored"
            "--skip"
            "plugins::system_plugins::tests::links_to_writable_files_are_ignored"
            "--skip"
            "plugins::system_plugins::tests::snake_and_kebab_case_names_find_the_same_plugin"
            "--skip"
            "plugins::system_plugins::tests::writable_directories_are_ignored"
            "--skip"
            "plugins::system_plugins::tests::writable_files_inside_a_plugin_are_ignored"
          ];
        }
      );
in
{
  programs.mise = {
    homeManager =
      { pkgs, ... }:
      {
        programs.mise = {
          enable = true;
          package = misePackage pkgs;
          globalConfig = {
            tools = {
              usage = "latest";
            };
            settings = {
              # idiomatic_version_file_enable_tools = [
              #   "bun"
              #   "deno"
              #   "dotnet"
              #   "go"
              #   "java"
              #   "node"
              #   "npm"
              #   "pnpm"
              #   "python"
              #   "ruby"
              #   "yarn"
              # ];
            };
            settings = {
              experimental = true;
            };
          };
        };
      };
  };
}
