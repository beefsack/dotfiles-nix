{
  pkgs,
  lib,
  config,
  ...
}:

{
  imports = [
    ../../modules/nixos/binary-cache.nix
    ../../modules/nixos/desktop.nix
    ../../modules/nixos/gaming.nix
    ../../modules/nixos/nvidia.nix
    ../../modules/nixos/printing.nix
    ../../modules/nixos/rgb.nix
    ../../modules/nixos/tts.nix
  ];

  boot.loader.systemd-boot.enable = lib.mkForce false;

  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
    configurationLimit = 8;
    autoGenerateKeys.enable = true;
  };

  boot.tmp.cleanOnBoot = true;

  fileSystems."/boot".options = lib.mkDefault [
    "fmask=0077"
    "dmask=0077"
  ];

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
  };

  networking.networkmanager = {
    enable = true;
    plugins = with pkgs; [
      networkmanager-openvpn
    ];
  };

  networking.firewall = {
    allowedTCPPorts = [ 22000 ];
    allowedUDPPorts = [
      21027
      22000
    ];
  };

  services.nordvpn.enable = true;

  time.timeZone = "Australia/Sydney";

  i18n.defaultLocale = "en_AU.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_AU.UTF-8";
    LC_IDENTIFICATION = "en_AU.UTF-8";
    LC_MEASUREMENT = "en_AU.UTF-8";
    LC_MONETARY = "en_AU.UTF-8";
    LC_NAME = "en_AU.UTF-8";
    LC_NUMERIC = "en_AU.UTF-8";
    LC_PAPER = "en_AU.UTF-8";
    LC_TELEPHONE = "en_AU.UTF-8";
    LC_TIME = "en_AU.UTF-8";
  };

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  security.polkit.enable = true;

  hardware.bluetooth.enable = true;

  services.libinput.enable = true;

  fonts.packages = with pkgs; [
    nerd-fonts.sauce-code-pro
  ];

  programs.fish.enable = true;
  users.users.beefsack = {
    isNormalUser = true;
    description = "Michael Alexander";
    extraGroups = [
      "docker"
      "networkmanager"
      "nordvpn"
      "scanner"
      "video"
      "wheel"
    ]
    ++ lib.optional config.beefsack.gaming.enable "gamemode";
    shell = pkgs.fish;
  };

  nixpkgs.config.allowUnfree = true;

  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      trusted-users = [
        "root"
        "beefsack"
      ];
      auto-optimise-store = true;
      extra-substituters = [ "https://nix-community.cachix.org" ];
      extra-trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
    };
    gc = {
      automatic = true;
      dates = "weekly";
    };
  };

  services.angrr = {
    enable = true;
    period = "14d";
    settings.temporary-root-policies.devenv = {
      path-regex = "/\\.devenv/";
      period = "14d";
    };
  };

  environment.systemPackages = with pkgs; [
    dracula-theme
    git
    ncdu
    neovim
    sbctl
    wirelesstools
  ];

  services.gvfs.enable = true;

  virtualisation.docker = {
    enable = true;
    autoPrune = {
      enable = true;
      dates = "weekly";
      flags = [
        "--all"
        "--filter=until=336h"
      ];
    };
    daemon.settings.builder.gc = {
      enabled = true;
      defaultKeepStorage = "20GB";
    };
  };

  programs.nix-ld.enable = true;

  programs.iftop.enable = true;

  services.flatpak.enable = true;
}
