{
  config,
  lib,
  pkgs,
  userName,
  ...
}:
let
  tuigreet = "${pkgs.tuigreet}/bin/tuigreet";
  session = "${pkgs.hyprland}/bin/Hyprland";
in
{
  # Auto-login uniquement sur les machines avec chiffrement de disque
  # (le mot de passe LUKS fait déjà office d'authentification).
  options.greetd.autoLogin = lib.mkEnableOption "auto-login via greetd initial_session";

  config = {
    services.greetd = {
      enable = true;
      settings = {
        default_session = {
          command = "${tuigreet} --greeting 'Welcome to NixOS!' --time --remember --cmd ${session}";
          user = "greeter";
        };
      }
      // lib.optionalAttrs config.greetd.autoLogin {
        initial_session = {
          command = "${session}";
          user = userName;
        };
      };
    };

    systemd.services.greetd.serviceConfig = {
      Type = "idle";
      StandardInput = "tty";
      StandardOutput = "tty";
      StandardError = "journal"; # Redirige les erreurs vers le journal plutôt que l'écran
      TTYReset = true;
      TTYVHangup = true;
      TTYVTDisallocate = true;
    };

    security.pam.services.greetd.enableGnomeKeyring = true;
  };
}
