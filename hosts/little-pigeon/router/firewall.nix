{ network, lib, ... }:

{
  services.openssh.openFirewall = lib.mkForce false;
  services.beszel.agent.openFirewall = lib.mkForce false;
  services.syncthing.openDefaultPorts = lib.mkForce false;

  networking.nftables.enable = true;
  networking.nat = {
    enable = true;
    # NixOS also generates the matching outbound forwarding rule.
    internalIPs = [ network.networks.trusted.subnet ];
  };

  networking.firewall = {
    enable = true;
    filterForward = true;
    interfaces.br-lan = {
      allowedTCPPorts = [ 53 22000 ];
      allowedUDPPorts = [ 53 67 21027 22000 ];
    };
  };
}
