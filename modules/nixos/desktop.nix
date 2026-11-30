{ lib, pkgs, ... }:

{
  services.displayManager = {
    sddm = {
      enable = true;
      wayland.enable = true;
      theme = "breeze";
    };
    defaultSession = "plasma";
  };

  services.desktopManager = {
    plasma6.enable = true;
    cosmic.enable = true;
    gnome.enable = true;
  };

  programs.hyprland = {
    enable = true;
    withUWSM = true;
  };

  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
  };

  services.xserver = {
    enable = true;
    desktopManager.xterm.enable = false;
    windowManager.i3 = {
      enable = true;
      extraPackages = with pkgs; [
        dmenu
        i3status
        i3lock
      ];
    };
  };

  programs.i3lock.enable = true;

  environment.systemPackages = with pkgs; [
    gnomeExtensions.appindicator
    gnome-tweaks
    (writeTextDir "share/sddm/themes/breeze/theme.conf.user" ''
      [General]
      type=image
      background=${../../home/.config/wallpaper/nixos.png}
    '')
  ];

  # Resolve conflict between plasma6 (ksshaskpass) and gnome/seahorse
  programs.ssh.askPassword = lib.mkForce "${pkgs.kdePackages.ksshaskpass}/bin/ksshaskpass";
}
