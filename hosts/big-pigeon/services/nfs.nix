{ network, ... }:

{
  services.nfs = {
    server = {
      enable = true;

      exports = ''
        /tank        ${network.networks.trusted.subnet}(ro,fsid=0,crossmnt,no_subtree_check)
        /tank/photos ${network.networks.trusted.subnet}(rw,sync,no_subtree_check,all_squash,anonuid=1000,anongid=1000)
        /tank/games  ${network.networks.trusted.subnet}(rw,sync,no_subtree_check,all_squash,anonuid=1000,anongid=1000)
        /tank/misc-storage ${network.networks.trusted.subnet}(rw,sync,no_subtree_check,all_squash,anonuid=1000,anongid=1000)
        /tank/music ${network.networks.trusted.subnet}(rw,sync,no_subtree_check,all_squash,anonuid=1000,anongid=1000)
        /tank/music-downloads ${network.networks.trusted.subnet}(rw,sync,no_subtree_check,all_squash,anonuid=1000,anongid=1000)
        /tank/videos ${network.networks.trusted.subnet}(rw,sync,no_subtree_check,all_squash,anonuid=1000,anongid=1000)
      '';
    };
  };

  networking.firewall.allowedTCPPorts = [ 2049 ];

  systemd.services.nfs-server = {
    after = [ "zfs-import-tank.service" ];
    requires = [ "zfs-import-tank.service" ];
  };
}
