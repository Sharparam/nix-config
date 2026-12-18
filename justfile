# https://just.systems

justfile_dir := justfile_directory()
flake_path := justfile_dir + "?submodules=1"
is_nixos := path_exists("/etc/NIXOS")
nh_sub := if is_nixos == "true" { "os" } else if os() == "macos" { "darwin" } else { "home" }

alias fmt := format

export NH_FLAKE := flake_path

default:
    @{{ just_executable() }} --justfile {{ justfile() }} --list

update *args:
    rom run '.#write-tack' {{ args }}

lock *args:
    rom run '.#write-lock' {{ args }}

check *args:
    rom flake check {{ args }}

format *args:
    rom fmt {{ args }}

build *args:
    nh {{ nh_sub }} build {{ args }}

test *args:
    nh {{ nh_sub }} test {{ args }}

switch *args:
    nh {{ nh_sub }} switch {{ args }}

boot *args:
    nh {{ nh_sub }} boot {{ args }}

# Deploy every deploy-rs node, or one host: `just deploy solaire --dry-activate`
[positional-arguments]
deploy *args:
    #!/usr/bin/env bash
    set -euo pipefail
    target={{ quote(flake_path) }}
    if [[ $# -gt 0 && $1 != -* ]]; then
        target+="#$1"
        shift
    fi
    exec deploy "$target" "$@"
