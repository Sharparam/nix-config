# https://just.systems

justfile_dir := justfile_directory()
flake_path := justfile_dir + "?submodules=1"
is_nixos := path_exists("/etc/NIXOS")
nh_sub := if is_nixos == "true" { "os" } else if os() == "macos" { "darwin" } else { "home" }

alias fmt := format

export NH_FLAKE := flake_path

default:
    @{{ just_executable() }} --justfile {{ justfile() }} --list

update:
    rom run '.#write-tack'

lock:
    rom run '.#write-lock'

check:
    rom flake check

format:
    rom fmt

build *args:
    nh {{ nh_sub }} build {{ args }}

test *args:
    nh {{ nh_sub }} test {{ args }}

switch *args:
    nh {{ nh_sub }} switch {{ args }}

boot *args:
    nh {{ nh_sub }} boot {{ args }}
