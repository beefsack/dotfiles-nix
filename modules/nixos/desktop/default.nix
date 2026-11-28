{ lib, ... }:

{
  imports = [
    ./cosmic.nix
    ./gnome.nix
    ./plasma6.nix
  ];

  options.beefsack.desktop = lib.mkOption {
    type = lib.types.enum [
      "plasma6"
      "cosmic"
      "gnome"
    ];
    default = "plasma6";
    description = "Desktop environment to enable.";
  };
}
