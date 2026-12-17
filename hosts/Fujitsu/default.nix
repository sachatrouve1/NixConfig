{
  pkgs,
  userName,
  hostName,
  useCachy,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    ./disko.nix
    ../../modules/core/preservation.nix
    ../../modules/hardware/nvidia.nix
    ../../modules/profiles/desktop.nix
    ../../modules/profiles/gaming.nix
    ../../modules/services/ssh.nix
    # ../../modules/services/sunshine.nix
    ../../modules/services/tetrapod.nix
  ];

  fileSystems."/persistent".neededForBoot = true;

  boot.kernelPackages =
    if useCachy then pkgs.cachyosKernels.linuxPackages-cachyos-latest else pkgs.linuxPackages_zen;

  networking.hostName = hostName; # Define your hostname.

  # Define a user account. Don't forget to set a password with 'passwd'.
  users.users.${userName} = {
    isNormalUser = true;
    description = userName;
    extraGroups = [
      "networkmanager"
      "wheel"
      "kvm"
    ];
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.05"; # Did you read the comment?
}
