{ pkgs, ... }:

{
  # Temporarily removed due to SANE backend errors
  # hardware.sane = {
  #   enable = true;
  #   brscan4.enable = true;
  #   brscan5.enable = true;
  # };

  services.printing = {
    enable = true;
    drivers = with pkgs; [
      gutenprint
      gutenprintBin
      cups-brother-hll3230cdw
    ];
  };
}
