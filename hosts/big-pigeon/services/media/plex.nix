{ ... }:

{
  services.plex = {
    enable = true;
    openFirewall = true;
    accelerationDevices = [
      "/dev/dri/renderD128"
    ];
  };

  users.users.plex.extraGroups = [ "media" ];
}

