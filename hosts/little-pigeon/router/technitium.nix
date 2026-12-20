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
  };

  # Technitium stores its settings in /var/lib/technitium-dns-server.
  # On a fresh install, restore a backup or configure these in the web UI.
  # Server domain: dns.home.arpa, in-memory statistics enabled
  # Web UI: 127.0.0.1:5380 (SSH tunnel)
  # DNS: 127.0.0.1:5354, 192.168.50.1:53, 100.96.187.114:53, [::]:53
  # Recursion: 127.0.0.1, 192.168.50.0/24, fe80::/10
  # Tailscale clients: 100.84.218.7 (Mac), 100.111.163.57 (Pixel 8), 100.90.176.12 (big-pigeon)
  # While temp.nix is enabled, also listen on 192.168.1.1:53 and allow 192.168.1.0/24.
  # DNS over QUIC: unfiltered.adguard-dns.com:853 (94.140.14.140 and 94.140.14.141)
  # Blocklist: https://raw.githubusercontent.com/hagezi/dns-blocklists/main/wildcard/multi-onlydomains.txt
}
