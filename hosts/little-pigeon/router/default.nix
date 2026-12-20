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

  networking.nameservers = [ "1.1.1.1" "9.9.9.9" ];
  networking.nat.externalInterface = "ppp0";

  environment.systemPackages = with pkgs; [
    ethtool
    tcpdump
  ];
}
