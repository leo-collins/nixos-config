{ config, lib, pkgs, ... }:

{
  boot.kernelModules = [ "ppp_generic" "pppoe" ];

  # Only ppp0 receives an IP address on the WAN.
  systemd.network.networks."10-upstream" = {
    matchConfig.Name = "eno1";
    networkConfig = {
      DHCP = "no";
      LinkLocalAddressing = "no";
      IPv6AcceptRA = false;
    };
    linkConfig.RequiredForOnline = "no";
  };

  sops.secrets.vodafone_options = {
    mode = "0400";
    restartUnits = [ "pppd-vodafone.service" ];
  };

  services.pppd = {
    enable = true;
    peers.vodafone.config = ''
      plugin pppoe.so
      nic-eno1
      file ${config.sops.secrets.vodafone_options.path}
      ifname ppp0
      noauth
      noipdefault
      defaultroute
      hide-password
      mtu 1492
      mru 1492
      persist
      maxfail 0
      holdoff 10
      lcp-echo-interval 20
      lcp-echo-failure 3
    '';
  };

  # Let LAN services start while PPPoE waits for the ONT.
  systemd.services.pppd-vodafone = {
    before = lib.mkForce [];
    after = [ "systemd-networkd.service" ];
    serviceConfig = {
      ExecStartPre = "${pkgs.coreutils}/bin/test -e /sys/class/net/eno1";
      TimeoutStartSec = "90s";
      RestartSec = lib.mkForce "10s";
    };
  };
}
