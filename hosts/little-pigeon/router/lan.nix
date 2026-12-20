{ lib, ... }:

{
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
      address = [ "192.168.50.1/24" ];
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
      no-resolv = true;

      server = [ "1.1.1.1" "9.9.9.9" ];

      domain = "home.arpa";
      local = "/home.arpa/";

      host-record = "router.home.arpa,192.168.50.1";

      dhcp-range = "192.168.50.100,192.168.50.199,255.255.255.0,1h";

      dhcp-option = [ "3,192.168.50.1" "6,192.168.50.1" ];

      dhcp-host = [
        "1c:61:b4:33:d8:c1,archer-c64,192.168.50.2"
      ];
    };
  };
}
