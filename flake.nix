{
  description = "beefsack's NixOS flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable-small";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    cosmic-manager = {
      url = "github:HeitorAugustoLN/cosmic-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    pushover-cli = {
      url = "github:beefsack/pushover-cli";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # TODO: Remove once https://github.com/NixOS/nixpkgs/pull/561724 reaches nixpkgs
    nixpkgs-rustdesk-drm = {
      url = "github:NixOS/nixpkgs/68385355d55c07977e81400c9d237bd949313cdf";
      flake = false;
    };
  };

  outputs =
    inputs@{
      nixpkgs,
      home-manager,
      lanzaboote,
      plasma-manager,
      cosmic-manager,
      pushover-cli,
      ...
    }:
    let
      commonModules = [
        lanzaboote.nixosModules.lanzaboote
        home-manager.nixosModules.home-manager
        {
          nixpkgs.overlays = [
            pushover-cli.overlays.default
          ];
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.users.beefsack = import ./hosts/common/home.nix;
          home-manager.backupFileExtension = "backup";
          home-manager.sharedModules = [
            plasma-manager.homeModules.plasma-manager
            cosmic-manager.homeManagerModules.default
          ];
        }
      ];

      mkHost =
        hostname:
        nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = commonModules ++ [
            { networking.hostName = nixpkgs.lib.mkDefault hostname; }
            ./hosts/${hostname}/configuration.nix
          ];
        };
    in
    {
      nixosConfigurations = {
        beefsack-den = mkHost "beefsack-den";
        beefsack-house = mkHost "beefsack-house";
        beefsack-laptop = mkHost "beefsack-laptop";
        beefsack-usb = mkHost "beefsack-usb";
      };

      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-tree;
    };
}
