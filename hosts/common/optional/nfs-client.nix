{ network, ... }:

let
  bigPigeon = network.devices.big-pigeon.address;
  nfsOptions = [
    "nfsvers=4.2"
    "rw"
    "x-systemd.automount"
    "noauto"
    "nofail"
    "x-systemd.idle-timeout=600"
    "x-systemd.device-timeout=5s"
  ];
in
{
  imports = [ ../../big-pigeon/services/media/group.nix ];

  # Remember to add shares to hosts/big-pigeon/services/nfs.nix
  # And rebuild on big-pigeon
  users.users.leo.extraGroups = [ "media" ];

  fileSystems."/mnt/big-pigeon/photos" = {
    device = "${bigPigeon}:/photos";
    fsType = "nfs";
    options = nfsOptions;
  };

  fileSystems."/mnt/big-pigeon/games" = {
    device = "${bigPigeon}:/games";
    fsType = "nfs";
    options = nfsOptions;
  };

  fileSystems."/mnt/big-pigeon/misc-storage" = {
    device = "${bigPigeon}:/misc-storage";
    fsType = "nfs";
    options = nfsOptions;
  };

  fileSystems."/mnt/big-pigeon/music" = {
    device = "${bigPigeon}:/music";
    fsType = "nfs";
    options = nfsOptions;
  };

  fileSystems."/mnt/big-pigeon/music-downloads" = {
    device = "${bigPigeon}:/music-downloads";
    fsType = "nfs";
    options = nfsOptions;
  };

  fileSystems."/mnt/big-pigeon/videos" = {
    device = "${bigPigeon}:/videos";
    fsType = "nfs";
    options = nfsOptions;
  };
}
