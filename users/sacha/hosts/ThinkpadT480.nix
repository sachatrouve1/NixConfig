{ pkgs, ... }:
{
  imports = [ ../common.nix ];

  home.packages = with pkgs; [
    twig-language-server
    intellij-idea
    phpstorm
    kdePackages.kleopatra
    stellarium
  ];
}
