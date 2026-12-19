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
    linkConfig = {
      RequiredForOnline = "no";
      # Allow 1500 bytes plus 8 bytes for PPPoE.
      # Vodafone support baby jumbo frames.
      MTUBytes = 1508;
    };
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
      mtu 1500
      mru 1500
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
      # Wait for networkd to apply the larger MTU before PPPoE discovery.
      ExecStartPre = "${pkgs.gnugrep}/bin/grep -qx 1508 /sys/class/net/eno1/mtu";
      TimeoutStartSec = "90s";
      RestartSec = lib.mkForce "10s";
    };
  };
}
