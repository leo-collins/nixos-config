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

    ipv4.method = "auto";

    ipv6.method = "auto";
  };
}
