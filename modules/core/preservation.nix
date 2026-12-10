{ userName, ... }:
{
  # Root en tmpfs : /etc/shadow repart de zéro à chaque boot, donc le mot de
  # passe doit venir d'un fichier persistant (généré avec `mkpasswd`).
  users.mutableUsers = false;
  users.users.${userName}.hashedPasswordFile = "/persistent/passwords/${userName}";

  preservation = {
    enable = true;

    preserveAt."/persistent" = {
      directories = [
        "/etc/nixos"
        "/etc/NetworkManager/system-connections"
        "/var/log"
        "/var/lib/bluetooth"
        "/var/lib/pipewire"
        "/var/lib/alsa"
        "/var/lib/systemd/backlight"
        "/var/lib/fwupd"
        "/var/lib/upower"
        "/var/lib/tailscale/"
        # tuigreet tourne en tant que "greeter" : il doit pouvoir écrire ici
        # pour --remember (sinon le dossier est créé en root:root)
        {
          directory = "/var/cache/tuigreet";
          user = "greeter";
          group = "greeter";
          mode = "0755";
        }
        "/var/lib/docker"
        "/var/lib/mysql"
        "/var/lib/libvirt"
        "/var/lib/ollama"
        "/var/www"
        {
          directory = "/var/lib/nixos";
          inInitrd = true;
        }
      ];

      files = [
        "/etc/adjtime"
        # Ne PAS persister /etc/passwd ni /etc/shadow : NixOS les régénère à
        # chaque boot, et un bind-mount par-dessus masque les utilisateurs
        # système (greeter, messagebus…). Les UID/GID sont gardés via
        # /var/lib/nixos, le mot de passe via hashedPasswordFile ci-dessous.
        {
          file = "/etc/machine-id";
          inInitrd = true;
        }
        {
          file = "/etc/ssh/ssh_host_ed25519_key";
          how = "symlink";
          configureParent = true;
        }
        {
          file = "/etc/ssh/ssh_host_ed25519_key.pub";
          how = "symlink";
          configureParent = true;
        }
        {
          file = "/etc/ssh/ssh_host_rsa_key";
          how = "symlink";
          configureParent = true;
        }
        {
          file = "/etc/ssh/ssh_host_rsa_key.pub";
          how = "symlink";
          configureParent = true;
        }
      ];
    };
  };

  # Prevent systemd-machine-id-commit failure with persistent machine-id
  systemd.suppressedSystemUnits = [ "systemd-machine-id-commit.service" ];
}
