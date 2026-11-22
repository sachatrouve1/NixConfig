{
  description = "Multi-host config";

  nixConfig = {
    extra-substituters = [ "https://cache.lantian.pub/lantian" ];
    extra-trusted-public-keys = [ "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=" ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";
    helium = {
      url = "github:oxcl/nix-flake-helium-browser";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    preservation = {
      url = "github:nix-community/preservation";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      nix-cachyos-kernel,
      helium,
      disko,
      preservation,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      inherit (nixpkgs) lib;

      # Generate configs
      mkHost =
        hostName: userName: useCachy:
        lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit
              inputs
              hostName
              userName
              useCachy
              ;
          };

          modules = [
            ./hosts/${hostName}

            disko.nixosModules.disko
            preservation.nixosModules.preservation

            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                extraSpecialArgs = {
                  inherit
                    inputs
                    hostName
                    userName
                    useCachy
                    ;
                };
                users.${userName} = import ./users/${userName}/hosts/${hostName}.nix;
              };
            }

            ({ pkgs, ... }: {
              # Apply CachyOS overlay if useCachy = true
              nixpkgs.overlays = [
                helium.overlays.default
              ]
              ++ lib.optional useCachy nix-cachyos-kernel.overlays.pinned;

              nix.settings = {
                substituters = [ "https://cache.lantian.pub/lantian" ];
                trusted-public-keys = [ "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=" ];
                trusted-users = [
                  "root"
                  "@wheel"
                ];
              };
            })
          ];
        };
    in
    {
      nixosConfigurations = {
        #                      system         user        useCachy

        # Standard kernel versions
        ThinkpadT480 = mkHost "ThinkpadT480" "sacha" false;
        Fujitsu = mkHost "Fujitsu" "sacha" false;
        Server0 = mkHost "Server0" "nixserver" false;

        # CachyOS kernel versions
        ThinkpadT480-cachy = mkHost "ThinkpadT480" "sacha" true;
        Fujitsu-cachy = mkHost "Fujitsu" "sacha" true;
      };
    };
}
