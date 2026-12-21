{ ... }:

{
  boot.kernel.sysctl."net.ipv6.conf.all.forwarding" = 1;

  systemd.network.networks = {
    "10-ppp" = {
      matchConfig.Name = "ppp0";
      linkConfig.RequiredForOnline = "no";

      # Preserve the IPv4 route and link-local addresses negotiated by pppd.
      networkConfig = {
        KeepConfiguration = true;
        LinkLocalAddressing = "ipv6";
        IPv6AcceptRA = false;
        DHCP = "ipv6";
      };

      dhcpV6Config = {
        WithoutRA = "solicit";
        PrefixDelegationHint = "::/56";
        UseDelegatedPrefix = true;
        UseDNS = false;
      };

      # PPP is point-to-point. DHCPv6 does not supply a default gateway.
      routes = [
        { Destination = "::/0"; }
      ];
    };

    "10-lan" = {
      networkConfig = {
        DHCPPrefixDelegation = true;
        IPv6SendRA = true;
      };

      dhcpPrefixDelegationConfig = {
        UplinkInterface = "ppp0";
        SubnetId = 0;
        Assign = true;
        Announce = true;
        Token = "static:::1";
      };

      # Advertise local DNS server on the bridge's link-local address.
      ipv6SendRAConfig = {
        EmitDNS = true;
        DNS = "_link_local";
      };
    };
  };

  networking.firewall = {
    extraInputRules = ''
      iifname "ppp0" meta nfproto ipv6 udp sport 547 udp dport 546 accept
    '';

    extraForwardRules = ''
      iifname "br-lan" oifname "ppp0" ip6 saddr 2000::/3 accept
    '';
  };
}
