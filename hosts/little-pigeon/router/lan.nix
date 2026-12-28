{ network, lib, ... }:

let
  lan = network.networks.trusted;
  hosts = lib.attrValues network.reservations;
  unique = xs: lib.length xs == lib.length (lib.unique xs);
in
{
  # Check that DHCP reservations as defined in lib/network.nix are valid
  assertions = [
    {
      assertion = unique (map (d: d.address) hosts)
        && unique (map (d: lib.toLower d.mac) hosts);
      message = "DHCP reservations must have unique addresses and MACs.";
    }
    {
      assertion = lib.all (d: d.network == "trusted" && lib.isInt d.id
        && d.id >= 2 && d.id <= 254 && (d.id < 100 || d.id > 199)) hosts;
      message = "Use trusted LAN reservations outside the gateway and DHCP pool.";
    }
  ];

  networking.networkmanager.enable = lib.mkForce false;
  networking.useDHCP = false;
  networking.useNetworkd = true;

  systemd.network = {
    enable = true;

    netdevs."10-lan".netdevConfig = {
      Name = "br-lan";
      Kind = "bridge";
    };

    networks."10-ports" = {
      matchConfig.Name = "enp1s0f[0-3]";
      networkConfig.Bridge = "br-lan";
      linkConfig.RequiredForOnline = "no";
    };

    networks."10-lan" = {
      matchConfig.Name = "br-lan";
      address = [ "${lan.gateway}/24" ];
      networkConfig = {
        ConfigureWithoutCarrier = true;
        IPv6AcceptRA = false;
      };
      linkConfig.RequiredForOnline = "no-carrier";
    };
  };

  services.dnsmasq = {
    enable = true;
    resolveLocalQueries = false;

    settings = {
      interface = "br-lan";
      bind-dynamic = true;
      port = 0;  # DHCP only
      domain = network.domain;

      dhcp-range = [
        "${lan.dhcp.start},${lan.dhcp.end},255.255.255.0,${lan.dhcp.leaseTime}"
      ];
      dhcp-option = [ "3,${lan.gateway}" "6,${lan.gateway}" ];
      dhcp-host = map (d: "${d.mac},${d.name},${d.address}") hosts;
    };
  };
}
