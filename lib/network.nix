{ lib }:

# define LAN devices we want to remain static
# DHCP reservations are made in `hosts/little-pigeon/router/lan.nix`

let
  domain = "home.arpa";

  networks = {
    trusted = {
      prefix = "192.168.50";
      vlan = null;  # VLAN tag - replace with 50
    };
  };

  # Future network examples
  #
  # guest = {
  #   prefix = "192.168.60";
  #   vlan = 60;
  # };
  #
  # iot = {
  #   prefix = "192.168.30";
  #   vlan = 30;
  # };

  devices = {
    archer-c64 = {
      # Wireless access point
      network = "trusted";
      id = 2;
      mac = "1c:61:b4:33:d8:c1";
    };

    heron = {
      network = "trusted";
      id = 10;
      mac = "a8:a1:59:ab:16:53";
    };

    big-pigeon = {
      network = "trusted";
      id = 21;
      mac = "86:a9:88:a2:06:31";
    };

    home-assistant = {
      # home assistant VM running on big-pigeon
      network = "trusted";
      id = 30;
      mac = "10:66:6a:57:a8:34";
    };

    tapo-c230 = {
      # WiFi camera
      network = "trusted";
      id = 40;
      mac = "60:15:6f:c5:d9:63";
    };
  };

  mkNetwork = name: network:
    let
      ip = id: "${network.prefix}.${toString id}";
    in
    network // {
      inherit name ip;

      subnet = "${network.prefix}.0/24";
      gateway = ip 1;

      interface =
        if network.vlan == null
        then "br-lan"
        else "vlan${toString network.vlan}";

      dhcp = {
        start = ip 100;
        end = ip 199;
        leaseTime = "1h";
      };
    };

  resolvedNetworks = lib.mapAttrs mkNetwork networks;
  resolvedDevices = lib.mapAttrs mkDevice devices;

  mkDevice = name: device:
    let
      network = resolvedNetworks.${device.network};
    in
    device // {
      inherit name;
      fqdn = "${name}.${domain}";
      address =
        if device ? id
        then network.ip device.id
        else null;
    };

in
{
  inherit domain;
  networks = resolvedNetworks;
  devices = resolvedDevices;
  reservations = lib.filterAttrs (_: device: device.address != null)
    resolvedDevices;
}
