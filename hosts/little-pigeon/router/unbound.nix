{ network, ... }:

{
  services.resolved.enable = false;
  # stop tailscale from changing little-pigeon's DNS config
  services.tailscale.extraSetFlags = [ "--accept-dns=false" ];

  # allow resolving tailscale devices by their short names (e.g. ping heron)
  # requires the magicDNS forwarding rule at the bottom
  networking.resolvconf.extraConfig = ''
    prepend_search="quail-godzilla.ts.net"
  '';

  services.unbound = {
    enable = true;
    checkconf = true;  # validate config at build time
    # allow `unbound-control` to inspect live stats
    # e.g. `sudo unbound-control stats_noreset`
    localControlSocketPath = "/run/unbound/unbound.ctl";

    settings = {
      server = let
        hosts = builtins.attrValues network.reservations;
      in {
        local-zone = [ ''"${network.domain}." static'' ];
        local-data = map (d: ''"${d.fqdn}. 300 IN A ${d.address}"'') hosts;
        local-data-ptr = map (d: ''"${d.address} ${d.fqdn}."'') hosts;

        prefetch = true;
        prefetch-key = true;

        serve-expired = true;
        serve-expired-ttl = 86400;
        serve-expired-client-timeout = 500;

        msg-cache-size = "32m";
        rrset-cache-size = "64m";

        num-threads = 2;
        extended-statistics = true;

        interface = [
          "127.0.0.1"
          network.networks.trusted.gateway
          "192.168.1.1"  # Temporary LAN
          "100.96.187.114"
          "::"
        ];

        access-control = [
          "127.0.0.0/8 refuse"
          "::1/128 allow"
          "127.0.0.1/32 allow"
          "${network.networks.trusted.subnet} allow"
          "192.168.1.0/24 allow"  # Temporary LAN
          "fe80::/10 allow"
          "100.64.0.0/10 allow"
          "fd7a:115c:a1e0::/48 allow"
        ];

        # respip enables RPZ filtering 
        module-config = ''"respip validator iterator"'';
      };

      # Hagezi multi normal blocklist
      rpz = [{
        name = "hagezi.multi.";
        url = "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/rpz/multi.txt";
        zonefile = "/var/lib/unbound/hagezi.rpz";
      }];

      # upstream DNS-over-TLS
      forward-zone = [{
        name = ".";
        forward-tls-upstream = true;
        forward-first = false;  # prevent fallback to unencrypted direct recursion

        forward-addr = [
          "94.140.14.140@853#unfiltered.adguard-dns.com"
          "94.140.14.141@853#unfiltered.adguard-dns.com"
        ];
      }
      {
        # magicDNS forwarding rules (since we disabled tailscale DNS above)
        name = "quail-godzilla.ts.net.";
        forward-addr = [ "100.100.100.100" ];
      }];
    };      
  };
}
