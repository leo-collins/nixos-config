{ pkgs, ... }:

{
  imports = [
    ./lan.nix
    ./firewall.nix
    ./wan.nix
    ./sqm.nix
    ./ipv6.nix
    ./technitium.nix
    ./temp.nix
  ];

  networking.nat.externalInterface = "ppp0";

  environment.systemPackages = with pkgs; [
    ethtool
    tcpdump
  ];
}
