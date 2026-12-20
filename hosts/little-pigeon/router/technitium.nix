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

  # Server domain: dns.home.arpa, in-memory statistics enabled

  # Web UI: 127.0.0.1:5380 (SSH tunnel)

  # Which IP addresses and ports Technitium listens on
  # Settings -> General -> DNS Server Local End Points
  #   - 127.0.0.1:5354 (Local apps)
  #   - 192.168.50.1:53 (Home LAN)
  #   - 192.168.1.1:53 (Old LAN - remove this when removing temp.nix)
  #   - 100.96.187.114:53 (Tailscale)
  #   - [::]:53  (All IPv6 interfaces)

  # Which clients are allowed to resolve external domains through Technitium
  # Settings -> Recursion -> Use Specified Network ACL
  #   - 127.0.0.1 (the router)
  #   - 192.168.50.0/24 (Home LAN)
  #   - 192.168.1.0/24 (Old LAN)
  #   - fe80::/10 (IPv6 link-local clients)
  #   - 100.64.0.0/10 (tailscale address range)
  #   - fd7a:115c:a1e0::/48 (tailscale ipv6 range)

  # For tailscale, we need MagicDNS enabled and 100.96.187.114 set as a global nameserver
  # Then enable 'Override DNS servers'.
  # Then enable 'Tailscale DNS' on each device.

  # DNS over QUIC: unfiltered.adguard-dns.com:853 (94.140.14.140 and 94.140.14.141)

  # Settings -> Blocking -> Allow / Block List URLs
  #   - https://raw.githubusercontent.com/hagezi/dns-blocklists/main/wildcard/multi-onlydomains.txt
}
