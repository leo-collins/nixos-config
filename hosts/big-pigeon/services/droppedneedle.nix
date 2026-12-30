{ config, pkgs, ... }:

let
  library = "/tank/music";
  completed = config.services.slskd.settings.directories.downloads;
  state = "/var/lib/droppedneedle";
in
{
  virtualisation.oci-containers.containers.droppedneedle = {
    image = "droppedneedle/droppedneedle:latest";
    ports = [ "127.0.0.1:8688:8688" ];
    environment = {
      PUID = "1000";
      PGID = toString config.users.groups.media.gid;
      UMASK = "002";
      TZ = "Europe/London";
      SLSKD_DOWNLOADS_PATH = "/data/slskd/complete";
    };
    volumes = [
      "${state}/config:/app/config"
      "${state}/cache:/app/cache"
      "${state}/plugins:/app/plugins"
      "${state}/imports:/app/imports"
      "${library}:/data/music"
      "${completed}:/data/slskd/complete"
    ];
  };

  systemd.services.docker-droppedneedle = {
    requires = [ "zfs-import-tank.service" "zfs-mount.service" ];
    wants = [ "slskd.service" ];
    after = [ "zfs-import-tank.service" "zfs-mount.service" "slskd.service" ];
    unitConfig.RequiresMountsFor = [ library completed ];
    serviceConfig = {
      StateDirectory = "droppedneedle";
      StateDirectoryMode = "0750";
      ExecStartPre = [
        "${pkgs.util-linux}/bin/mountpoint -q /tank"
        "${pkgs.coreutils}/bin/test -d ${library}"
        "${pkgs.coreutils}/bin/test -d ${completed}"
      ];
    };
  };

  services.caddy.virtualHosts."music-requests.int.big-pigeon.com" = {
    useACMEHost = "int.big-pigeon.com";
    extraConfig = "reverse_proxy 127.0.0.1:8688";
  };
}
