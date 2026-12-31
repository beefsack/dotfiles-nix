{ inputs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../common
    inputs.nixos-hardware.nixosModules.lenovo-thinkpad
    ../../modules/nixos/rustdesk.nix
    ../../modules/nixos/thinkpad-x12-fn-swap.nix
  ];

  beefsack.binaryCache.enable = true;
  beefsack.gaming.enable = true;

  services.power-profiles-daemon.enable = true;

  fileSystems = {
    "/".options = [ "compress=zstd" ];
    "/home".options = [ "compress=zstd" ];
  };
  services.btrfs.autoScrub.enable = true;

  system.stateVersion = "25.11";
}
