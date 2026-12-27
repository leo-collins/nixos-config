{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./networking.nix
    ./secrets.nix
    ./system.nix
    ./storage.nix
    ./packages.nix

    ../common/global
    ../common/users/leo

    ../common/optional/ssh.nix
    ../common/optional/zswap.nix
    ../common/optional/tailscale.nix 
    ../common/optional/btop-intel.nix
    ../common/optional/intel-graphics.nix
    ../common/optional/syncthing.nix
    
    # Services
    ./services/crowdsec.nix  # TODO: move this to router
    ./services/immich.nix
    ./services/frigate.nix
    ./services/navidrome.nix
    ./services/incus.nix
    ./services/nfs.nix
    ./services/samba.nix
    ./services/caddy.nix
    ./services/tailscale_proxy.nix
    ./services/slskd.nix
    ./services/droppedneedle.nix
    ./services/qbittorrent.nix
    ./services/actual.nix
    ./services/dawarich.nix
    ./services/aurral.nix

    ./services/beszel.nix  # beszel hub
    ../common/optional/beszel.nix  # beszel agent

    ./services/media

    ./services/minecraft.nix
  ];
}
