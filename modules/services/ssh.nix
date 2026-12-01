{ userName, ... }:
{
  users.users.${userName}.openssh.authorizedKeys.keys = [
    # ThinkpadT480
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOJDBhDGYjnmWxGwZrckgjgNsLlFAjnDOKR2LYMBh6qD"
  ];

  services = {
    openssh = {
      enable = true;
      openFirewall = true;
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "no";
        AllowUsers = [ "${userName}" ];
        MaxAuthTries = 3;
        PerSourcePenalties = "crash:3600s authfail:3600s max:86400s";
      };
    };

    tailscale.enable = true;
  };
}
