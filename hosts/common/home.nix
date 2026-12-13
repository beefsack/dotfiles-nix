{ config, osConfig, ... }:

{
  imports = [
    ../../modules/home/ai.nix
    ../../modules/home/desktop
    ../../modules/home/git.nix
    ../../modules/home/packages.nix
    ../../modules/home/terminal.nix
    ../../modules/home/vscode.nix
  ];

  home.username = "beefsack";
  home.homeDirectory = "/home/beefsack";

  home.sessionVariables = {
    EDITOR = "nvim";
    RUST_MIN_STACK = "134217728";
    CARGO_BUILD_BUILD_DIR = "${config.xdg.cacheHome}/cargo/build";
    OPENCODE_ENABLE_EXA = "1";
    PUSHOVER_TITLE = osConfig.networking.hostName;
  };

  xdg.configFile."wallpaper/nixos.png".source = ../../home/.config/wallpaper/nixos.png;

  home.stateVersion = osConfig.system.stateVersion;

  programs.home-manager.enable = true;
}
