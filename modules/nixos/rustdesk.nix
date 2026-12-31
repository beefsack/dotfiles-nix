{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  # TODO: Use pkgs.rustdesk-flutter once it supports DRM capture, which it needs
  # to show a Wayland login screen: https://github.com/NixOS/nixpkgs/pull/561724
  drmPkgs = "${inputs.nixpkgs-rustdesk-drm}/pkgs/by-name";
  package = pkgs.callPackage "${drmPkgs}/ru/rustdesk-flutter/package.nix" {
    libdrmtap = pkgs.callPackage "${drmPkgs}/li/libdrmtap/package.nix" { };
  };
in
{
  environment.systemPackages = [ package ];
  hardware.uinput.enable = true;

  # sudo starts the session server directly, bypassing the Flutter wrapper.
  environment.sessionVariables.GST_PLUGIN_PATH = lib.mkDefault (
    lib.makeSearchPath "lib/gstreamer-1.0" [
      pkgs.pipewire
      pkgs.gst_all_1.gst-plugins-base
      pkgs.gst_all_1.gstreamer.out
    ]
  );

  systemd.services.rustdesk = {
    description = "RustDesk";
    wantedBy = [ "multi-user.target" ];
    requires = [ "network.target" ];
    after = [ "systemd-user-sessions.service" ];

    path = [
      (dirOf config.security.wrapperDir)
      pkgs.bash
      pkgs.gawk
      pkgs.glibc.getent
      pkgs.procps
      pkgs.which
      pkgs.xauth
      pkgs.xrandr
    ];

    environment = {
      PULSE_LATENCY_MSEC = "60";
      PIPEWIRE_LATENCY = "1024/48000";
    };

    serviceConfig = {
      Type = "simple";
      ExecStart = "${lib.getExe package} --service";
      Restart = "on-failure";
      RestartSec = 5;
      KillMode = "mixed";
      TimeoutStopSec = 30;
      User = "root";
      LimitNOFILE = 100000;
      PrivateTmp = false;
    };
  };
}
