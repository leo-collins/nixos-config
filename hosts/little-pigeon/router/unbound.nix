{ pkgs, ... }:

let
  rev = "222c4e8a88ba791909342f77dcb7a03219618889";

  blocklist = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/hagezi/dns-blocklists/${rev}/rpz/multi.txt";
    hash = "sha256-2YHinnQgQF6aIFLtptUYJKoG9DkO6WpUTwT3B2oK7Zs=";
  };
in
{
  services.resolved.settings.Resolve = {
    DNS = [ "127.0.0.1:5354" ];
    FallbackDNS = [];
  };

  services.unbound = {
    enable = true;
    resolveLocalQueries = false;
    checkconf = true;  # validate config at build time

    settings = {
      server = {
        interface = [
          "127.0.0.1@5354"
          "192.168.50.1"
          "192.168.1.1"  # Temporary LAN
          "100.96.187.114"
          "::"
        ];

        access-control = [
          "127.0.0.0/8 refuse"
          "::1/128 refuse"
          "127.0.0.1/32 allow"
          "192.168.50.0/24 allow"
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
        zonefile = "${blocklist}";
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
      }];
    };      
  };
}
