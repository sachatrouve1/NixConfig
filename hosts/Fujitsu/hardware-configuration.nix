# Minimal en attendant une régénération sur la machine avec :
#   nixos-generate-config --no-filesystems --show-hardware-config
# (les systèmes de fichiers sont gérés par disko.nix)
{ lib, ... }:
{
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
