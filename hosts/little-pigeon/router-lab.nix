{ lib, ... }:
{
  networking = {
    networkmanager.enable = lib.mkForce false;
    useDHCP = false;
    useNetworkd = true;
    nat = {
      enable = true;
      externalInterface = "eno1";
      internalIPs = [ "192.168.50.0/24" ];
    };
    firewall = {
      filterForward = true;
      interfaces.br-lan = {
        allowedTCPPorts = [ 53 ];
        allowedUDPPorts = [ 53 67 ];
      };
      extraForwardRules = ''
        iifname "br-lan" oifname "eno1" ip daddr { 10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16 } drop
        iifname "br-lan" oifname "eno1" ip saddr 192.168.50.0/24 accept
      '';
    };
  };
  services.openssh.openFirewall = lib.mkForce false;
  services.beszel.agent.openFirewall = lib.mkForce false;

  systemd.network = {
    enable = true;
    netdevs."10-lan".netdevConfig = {
      Kind = "bridge";
      Name = "br-lan";
    };
    networks = {
      "10-upstream" = {
        matchConfig.Name = "eno1";
        networkConfig.DHCP = "ipv4";
      };
      "10-ports" = {
        matchConfig.Name = "enp1s0f[0-3]";
        networkConfig.Bridge = "br-lan";
        linkConfig.RequiredForOnline = "no";
      };
      "10-lan" = {
        matchConfig.Name = "br-lan";
        address = [ "192.168.50.1/24" ];
        networkConfig = {
          ConfigureWithoutCarrier = true;
          IPv6AcceptRA = false;
        };
        linkConfig.RequiredForOnline = "no";
      };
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
    };
  };
}
