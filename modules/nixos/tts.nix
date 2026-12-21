{
  # The voice model is downloaded on first start to /var/lib/wyoming/piper
  # and pinned by that first download; delete the directory to refresh it.
  services.wyoming.piper.servers.cori = {
    enable = true;
    voice = "en_GB-cori-high";
    uri = "tcp://127.0.0.1:10200";
    zeroconf.enable = false;
  };
}
