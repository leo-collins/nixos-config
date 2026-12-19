{ pkgs, ... }:

let
  # CAKE rates include the estimated Ethernet and PPPoE overhead.
  download = "980mbit";
  upload = "110mbit";
  overhead = "overhead 46 mpu 84 noatm";
  device = "sys-subsystem-net-devices-ppp0.device";
in
{
  boot.kernelModules = [
    "sch_cake"
    "sch_ingress"
    "ifb"
    "cls_matchall"
    "act_mirred"
  ];

  # Follow the lifetime of ppp0, including reconnects within the same pppd process.
  systemd.services.sqm = {
    description = "CAKE traffic shaping for Vodafone PPPoE";
    wantedBy = [ device ];
    bindsTo = [ device ];
    after = [ device ];
    path = [ pkgs.iproute2 ];

    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      RuntimeDirectory = "sqm";
    };

    script = ''
      # Fail without replacing any manually installed queues.
      ip link add ifb-wan type ifb
      touch /run/sqm/ifb
      ip link set ifb-wan up

      tc qdisc add dev ifb-wan root cake bandwidth ${download} \
        besteffort dual-dsthost nat ingress ${overhead}

      tc qdisc add dev ppp0 root handle 1: cake bandwidth ${upload} \
        besteffort dual-srchost nat ${overhead}
      touch /run/sqm/upload

      # Redirect both IPv4 and IPv6 downloads to the shaped interface.
      tc qdisc add dev ppp0 handle ffff: ingress
      touch /run/sqm/ingress
      tc filter add dev ppp0 parent ffff: protocol all matchall \
        action mirred egress redirect dev ifb-wan
    '';

    postStop = ''
      if [ -e /run/sqm/ingress ]; then
        tc qdisc del dev ppp0 ingress || true
      fi
      if [ -e /run/sqm/upload ]; then
        tc qdisc del dev ppp0 root handle 1: || true
      fi
      if [ -e /run/sqm/ifb ]; then
        ip link del ifb-wan || true
      fi
    '';
  };
}
