{ config, lib, ... }:

{
  config = lib.mkIf (config.beefsack.desktop == "plasma6") {
    services.desktopManager.plasma6.enable = true;
    services.displayManager.sddm = {
      enable = true;
      wayland.enable = true;
      theme = "Dracula";
    };
  };
}
