{
  pkgs,
  osConfig,
  config,
  ...
}:

{
  home.packages = with pkgs; [
    # archives
    p7zip
    unzip
    xz
    zip

    # networking tools
    dnsutils

    # misc
    cheese
    discord
    file
    gawk
    gnused
    gnutar
    pushover-cli
    pv
    (writeShellScriptBin "say" ''
      exec ${python3.withPackages (ps: [ ps.wyoming ])}/bin/python3 ${./wyoming-say.py} "$@"
    '')
    tree
    which
    wl-clipboard
    zstd

    # monitoring
    lm_sensors
    sysstat

    # system call monitoring
    lsof
    ltrace
    strace

    # system tools
    ethtool
    pciutils
    usbutils

    # programming
    cargo-cache
    gcc
    just
    mold
    nodejs
    python3

    # printing/scanning
    system-config-printer

    # productivity
    libreoffice-stable

    # games
    sgt-puzzles

    # video
    ffmpeg
    vlc

    # video editing
    shotcut

    # image editing
    gimp
    inkscape

    # data tools
    qsv
    yq-go
  ];

  programs.gh.enable = true;
  programs.gpg.enable = true;
  programs.jq.enable = true;
  programs.rclone.enable = true;
  programs.ripgrep.enable = true;
  programs.uv.enable = true;
  programs.btop = {
    enable = true;
    settings = {
      color_theme = "dracula";
      theme_background = false;
    };
    package = if osConfig.beefsack.nvidia.enable then pkgs.btop-cuda else pkgs.btop;
  };
  programs.neovim = {
    enable = true;
    withRuby = false;
    withPython3 = false;
  };
  programs.chromium.enable = true;
  programs.firefox = {
    enable = true;
    # Adopting new default from 26.05 (previously ".mozilla/firefox")
    configPath = "${config.xdg.configHome}/mozilla/firefox";
  };
  programs.obs-studio.enable = true;
  services.syncthing.enable = true;
}
