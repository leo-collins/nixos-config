{ config, pkgs, ... }:

{
  virtualisation.oci-containers.containers.musicgrabber = {
    image = "g33kphr33k/musicgrabber:latest";
    ports = [ "127.0.0.1:38274:8080" ];
    volumes = [
      "/tank/music:/music"
      "/var/lib/musicgrabber:/data"
      "/tank/music-downloads/complete:/downloads"
    ];
    environment = {
      MUSIC_DIR = "/music";
      DB_PATH = "/data/music_grabber.db";
      PUID = "1000";
      PGID = toString config.users.groups.media.gid;
      TZ = "Europe/London";
      SLSKD_DOWNLOADS_PATH = "/downloads";
    };
    extraOptions = [ "--shm-size=2g" ];
  };

  systemd.services.docker-musicgrabber = {
    requires = [ "zfs-import-tank.service" "zfs-mount.service" ];
    after = [ "zfs-import-tank.service" "zfs-mount.service" ];
    unitConfig.RequiresMountsFor = [ "/tank/music" ];
    serviceConfig = {
      StateDirectory = "musicgrabber";
      ExecStartPre = [ "${pkgs.util-linux}/bin/mountpoint -q /tank" ];
    };
  };
}
