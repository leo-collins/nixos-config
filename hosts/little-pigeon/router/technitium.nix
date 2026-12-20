{ ... }:

{
  services.technitium-dns-server = {
    enable = true;
    openFirewall = false;
  };

  # Preserve systemd-resolved and Tailscale split DNS on the router.
  services.resolved.settings.Resolve = {
    DNS = [ "127.0.0.1:5354" ];
    FallbackDNS = [];
  };

  systemd.services.technitium-dns-server = {
    wants = [ "network-online.target" ];
    after = [ "network-online.target" "dnsmasq.service" ];

    environment = {
      DNS_SERVER_DOMAIN = "dns.home.arpa";

      DNS_SERVER_WEB_SERVICE_LOCAL_ADDRESSES = "127.0.0.1";
      DNS_SERVER_WEB_SERVICE_HTTP_PORT = "5380";

      DNS_SERVER_RECURSION = "UseSpecifiedNetworkACL";
      DNS_SERVER_RECURSION_NETWORK_ACL = "127.0.0.1,192.168.50.0/24,192.168.1.0/24,fe80::/10";

      DNS_SERVER_FORWARDER_PROTOCOL = "Quic";
      DNS_SERVER_FORWARDERS =
        "unfiltered.adguard-dns.com (94.140.14.140:853),unfiltered.adguard-dns.com (94.140.14.141:853)";

      DNS_SERVER_ENABLE_BLOCKING = "true";
      DNS_SERVER_BLOCK_LIST_URLS =
        "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/wildcard/multi-onlydomains.txt";

      DNS_SERVER_STATS_ENABLE_IN_MEMORY_STATS = "true";
    };
  };
}
