{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../common
  ];

  hardware.cpu = {
    amd.updateMicrocode = true;
    intel.updateMicrocode = true;
  };

  services.journald.settings.Journal = {
    Storage = "volatile";
    RuntimeMaxUse = "30M";
  };

  fileSystems = {
    "/".options = [ "compress=zstd" ];
  };
  services.btrfs.autoScrub.enable = true;

  system.stateVersion = "23.11";
}
