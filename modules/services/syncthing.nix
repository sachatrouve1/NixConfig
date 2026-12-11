_: {
  services.syncthing = {
    enable = true;
    openDefaultPorts = true;
    user = "sacha";
    group = "users";
    dataDir = "/home/sacha";
    configDir = "/home/sacha/.local/state/syncthing";
  };
}
