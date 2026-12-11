{
  config,
  pkgs,
  lib,
  hostName,
  ...
}:
let
  mainDotfiles = ../../dotfiles/main;
  hostDotfiles = ../../dotfiles/hosts + "/${hostName}";

  # Standard dotfiles, overlaid with dotfiles/hosts/<hostName>/ when it exists
  # (same layout as dotfiles/main: host files replace or add to the standard ones)
  dotfiles = pkgs.runCommandLocal "dotfiles-${hostName}" { } ''
    cp -r ${mainDotfiles} $out
    chmod -R u+w $out
    ${lib.optionalString (builtins.pathExists hostDotfiles) ''
      cp -r ${hostDotfiles}/. $out/
    ''}
    # GTK CSS needs absolute paths (wofi background logo, imported stylesheet)
    substituteInPlace $out/config/wofi/style.css $out/config/wofi/clipboard.css \
      --replace-fail "@HOME@" "${config.home.homeDirectory}"
  '';
in
{
  home = {
    packages = with pkgs; [
      hyprpicker
      hyprlock
      hypridle
      hyprsunset
      hyprcursor
      hyprshade
      xdg-desktop-portal-hyprland
      gvfs
      qt5.qtwayland
      qt6.qtwayland

      waybar
      wofi
      pywal
      grim
      slurp
      wl-clipboard
      awww
      swaynotificationcenter
      wlogout
      nwg-look
      nwg-displays
      papirus-icon-theme
      adwaita-icon-theme
      material-black-colors
      themechanger
      bibata-cursors
      xdotool
      jq

      nerd-fonts.jetbrains-mono
      nerd-fonts.caskaydia-cove
      nerd-fonts.symbols-only
      nerd-fonts._0xproto
      dejavu_fonts
      noto-fonts
      noto-fonts-color-emoji
      material-symbols
      google-fonts
    ];

    # Copy scripts
    file.".local/hypr/bin" = {
      source = "${dotfiles}/local/hypr/bin";
      recursive = true;
      executable = true;
    };

    # Copy nemo actions
    file.".local/share/nemo/actions" = {
      source = "${dotfiles}/local/share/nemo/actions";
      recursive = true;
    };
  };

  # Copy configs
  xdg = {
    configFile = {
      fastfetch.source = "${dotfiles}/config/fastfetch";
      foot.source = "${dotfiles}/config/foot";
      "gtk-3.0".source = "${dotfiles}/config/gtk-3.0";
      "gtk-4.0".source = "${dotfiles}/config/gtk-4.0";
      wofi.source = "${dotfiles}/config/wofi";
      "wal/templates".source = "${dotfiles}/config/wal/templates";
      "wal/hooks".source = "${dotfiles}/config/wal/hooks";
      wlogout.source = "${dotfiles}/config/wlogout";
      hypr = {
        source = "${dotfiles}/config/hypr";
        recursive = true;
      };
      waybar = {
        source = "${dotfiles}/config/waybar";
        recursive = true;
      };
    };
  };
}
