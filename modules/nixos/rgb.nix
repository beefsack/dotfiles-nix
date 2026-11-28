# Based on https://wiki.nixos.org/wiki/OpenRGB

{
  pkgs,
  lib,
  config,
  ...
}:

let
  cfg = config.beefsack.rgb;

  no-rgb = pkgs.writeShellApplication {
    name = "no-rgb";
    runtimeInputs = [
      pkgs.openrgb
      pkgs.gnugrep
    ];
    text = ''
      num_devices=$(openrgb --noautoconnect --list-devices | grep -cE '^[0-9]+: ' || true)
      for ((i = 0; i < num_devices; i++)); do
        openrgb --noautoconnect --device "$i" --mode static --color 000000
      done
    '';
  };
in
{
  options.beefsack.rgb = {
    turnOffOnBoot = lib.mkEnableOption "automatically turn off all RGB lighting on boot";
  };

  config = lib.mkIf cfg.turnOffOnBoot {
    hardware.i2c.enable = true;
    boot.kernelModules = [ "i2c-dev" ];
    services.udev.packages = [ pkgs.openrgb ];

    systemd.services.no-rgb = {
      description = "Turn off all RGB lighting";
      serviceConfig = {
        ExecStart = lib.getExe no-rgb;
        Type = "oneshot";
      };
      wantedBy = [ "multi-user.target" ];
    };
  };
}
