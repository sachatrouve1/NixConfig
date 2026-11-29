{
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
        "/var/cache/tuigreet"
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
        "/etc/shadow"
        "/etc/passwd"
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
