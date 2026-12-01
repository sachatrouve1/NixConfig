{ pkgs, userName, ... }:
{
  hardware.sane = {
    enable = true;
  };

  users.users.${userName} = {
    extraGroups = [
      "scanner"
      "lp"
    ];
  };

  environment.systemPackages = with pkgs; [
    simple-scan
  ];
}
