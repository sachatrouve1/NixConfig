_: {
  imports = [
    ../hardware/audio.nix
    ../hardware/bluetooth.nix
    ../hardware/boot.nix
    ../hardware/swap.nix
    ../core/base.nix
    ../core/locale.nix
    ../core/shell.nix
    ../core/firewall.nix
    ../core/hardening.nix
    ../services/greetd.nix
    ../core/hypr_env.nix
    ../services/docker.nix
    ../services/thunar.nix
    ../services/nix-ld.nix
    ../services/virtual.nix
    ../services/wine.nix
    ../services/syncthing.nix
    #../services/ollama.nix
  ];
}
