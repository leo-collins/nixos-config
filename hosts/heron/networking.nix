{ ... }:

{
  networking.hostName = "heron";
  networking.networkmanager.ensureProfiles.profiles."living-room-nixos" = {
    connection = {
      id = "living-room-nixos";
      type = "ethernet";
      interface-name = "enp0s31f6";
      autoconnect = true;
    };

    ipv4 = {
      method = "manual";
      address1 = "192.168.1.10/24,192.168.1.1";
      dns = "192.168.50.1";
    };

    ipv6.method = "auto";
  };
}
