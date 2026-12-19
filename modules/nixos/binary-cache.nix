{
  config,
  lib,
  ...
}:

let
  cfg = config.beefsack.binaryCache;

  peers = {
    beefsack-den = "beefsack-den-1:QlCibRw8Qn9beAd6MCnuTVFIdSAbnLe7rhh+rZVE4ZM=";
    beefsack-house = "beefsack-house-1:L6iaPO35bcC99M6A24/W+f9SQtBoy68x0F8Z+K40MqE=";
    beefsack-laptop = "beefsack-laptop-1:N2LgEP+A108g2iB2ZL33RNzh9e+Mg28RxaCmlD10oCM=";
  };

  peerNames = lib.filter (name: name != config.networking.hostName) (lib.attrNames peers);
in
{
  options.beefsack.binaryCache.enable = lib.mkEnableOption "LAN binary cache mesh (Harmonia over mDNS)";

  config = lib.mkIf cfg.enable {
    services.avahi = {
      enable = true;
      nssmdns4 = true;
      settings.publish = {
        disable-publishing = false;
        publish-addresses = true;
      };
    };

    services.harmonia.cache = {
      enable = true;
      signKeyPaths = [ "/var/lib/secrets/harmonia.key" ];
      settings.priority = 30;
    };

    networking.firewall.allowedTCPPorts = [ 5000 ];

    systemd.tmpfiles.rules = [
      "d /var/lib/secrets 0700 root root -"
    ];

    nix.settings = {
      connect-timeout = 3;
      # Expire cached cache-info quickly so a peer that is now off fails once at nix-cache-info instead of timing out per path
      narinfo-cache-meta-ttl = 60;
      # retry-attempts=1: fail over immediately instead of retrying a dead LAN peer
      extra-substituters = map (name: "http://${name}.local:5000?retry-attempts=1") peerNames;
      extra-trusted-public-keys = lib.attrValues peers;
    };
  };
}
