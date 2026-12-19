{ config, lib, pkgs, ... }:

let
  vlanId = config.router.vlanId;
  tagged = vlanId != null;
  carrier = if tagged then "wan${toString vlanId}" else "eno1";

  # Only ppp0 receives an IP address on the WAN.
  ethernet = {
    DHCP = "no";
    LinkLocalAddressing = "no";
    IPv6AcceptRA = false;
  };
in
{
  options.router.vlanId = lib.mkOption {
    type = lib.types.nullOr (lib.types.ints.between 1 4094);
    default = null;
    description = "Optional VLAN ID for Vodafone PPPoE on eno1.";
  };

  config = {
    boot.kernelModules = [ "ppp_generic" "pppoe" ] ++ lib.optional tagged "8021q";

    systemd.network = {
      networks."10-upstream" = {
        matchConfig.Name = "eno1";
        networkConfig = ethernet // lib.optionalAttrs tagged {
          VLAN = [ carrier ];
        };
        linkConfig.RequiredForOnline = "no";
      };

      netdevs."10-vodafone" = lib.mkIf tagged {
        netdevConfig = {
          Name = carrier;
          Kind = "vlan";
        };
        vlanConfig.Id = vlanId;
      };

      networks."10-vodafone" = lib.mkIf tagged {
        matchConfig.Name = carrier;
        networkConfig = ethernet;
        linkConfig.RequiredForOnline = "no";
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
        nic-${carrier}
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
        ExecStartPre = "${pkgs.coreutils}/bin/test -e /sys/class/net/${carrier}";
        TimeoutStartSec = "90s";
        RestartSec = lib.mkForce "10s";
      };
    };
  };
}
