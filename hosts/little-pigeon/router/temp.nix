{ network, ... }:

# temporary subnet

{
  systemd.network.networks."10-lan".address = [
    "192.168.1.1/24"
  ];

  networking.nat.internalIPs = [
    "192.168.1.0/24"
  ];

  networking.firewall.extraForwardRules = ''
    iifname "br-lan" oifname "br-lan" \
      ip saddr 192.168.1.0/24 \
      ip daddr ${network.networks.trusted.subnet} accept

    iifname "br-lan" oifname "br-lan" \
      ip saddr ${network.networks.trusted.subnet} \
      ip daddr 192.168.1.0/24 accept
  '';
}
