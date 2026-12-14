{ ... }:
{
  # Streaming de jeux (host) : on s'y connecte avec Moonlight.
  # Interface web de configuration / appairage : https://localhost:47990
  # Config et appareils appairés stockés dans ~/.config/sunshine (/home est persistant).
  services.sunshine = {
    enable = true;
    # Démarre avec la session graphique (service utilisateur systemd)
    autoStart = true;
    # Nécessaire pour la capture KMS sous Wayland (Hyprland)
    capSysAdmin = true;
    # TCP 47984, 47989, 47990, 48010 / UDP 47998-48000, 48002, 48010
    openFirewall = true;
  };
}
