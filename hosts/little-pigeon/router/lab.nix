{ lib, ... }:

{
  imports = [
    ./lan.nix
    ./firewall.nix
  ];

  systemd.network.networks."10-upstream" = {
    matchConfig.Name = "eno1";
    networkConfig.DHCP = "ipv4";
  };

  networking.nat.externalInterface = "eno1";

  # Keep lab clients off the upstream home network.
  networking.firewall.extraForwardRules = lib.mkBefore ''
    iifname "br-lan" oifname "eno1" ip daddr { 10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16 } drop
  '';
}
