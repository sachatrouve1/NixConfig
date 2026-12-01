{ config, userName, ... }:
{
  # Desktop (Fujitsu) with a dedicated GTX 1060 and no iGPU: the NVIDIA card
  # drives the displays directly, so no PRIME setup here.
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware = {
    # Nvidia graphics
    graphics = {
      enable = true;
    };

    nvidia = {
      # Modesetting is required.
      modesetting.enable = true;
      # Enable the Nvidia settings menu,
      # accessible via `nvidia-settings`.
      nvidiaSettings = true;
      open = false;
      # GTX 1060 (Pascal, GP106) is only supported by the legacy 580.xx drivers
      package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
    };

    # Luminosity for external display:
    i2c.enable = true;
  };

  # Wayland / Hyprland on NVIDIA
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
    GBM_BACKEND = "nvidia-drm";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
  };

  users.users.${userName}.extraGroups = [ "i2c" ];
}
