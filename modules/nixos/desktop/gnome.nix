{
  config,
  lib,
  pkgs,
  ...
}:

{
  config = lib.mkIf (config.beefsack.desktop == "gnome") {
    services.desktopManager.gnome.enable = true;
    services.displayManager.gdm.enable = true;
    environment.systemPackages = [
      pkgs.gnomeExtensions.appindicator
      pkgs.gnome-tweaks
    ];
  };
}
