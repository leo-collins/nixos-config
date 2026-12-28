{ pkgs, ... }:

{
  imports = [
    ./lan.nix
    ./firewall.nix
    # ./crowdsec.nix  # Enable this if opening ports
    ./wan.nix
    ./sqm.nix
    ./ipv6.nix
    ./unbound.nix
  ];

  networking.nat.externalInterface = "ppp0";

  environment.systemPackages = with pkgs; [
    ethtool
    tcpdump
  ];
}
