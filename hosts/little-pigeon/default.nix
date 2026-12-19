{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./networking.nix
    ./system.nix
    ./secrets.nix
    ./niri.nix  # little-pigeon-specific niri config (monitor, etc.)

    ../common/global
    ../common/users/leo

    ../common/optional/zswap.nix
    ../common/optional/intel-graphics.nix
    ../common/optional/ssh.nix
    ../common/optional/nfs-client.nix
    ../common/optional/tailscale.nix
    ../common/optional/audio.nix
    ../common/optional/niri.nix
    ../common/optional/noctalia.nix
    ../common/optional/noctalia-greeter.nix
    ../common/optional/btop-intel.nix
    ../common/optional/syncthing.nix
    ../common/optional/beszel.nix

    ./router
  ];

  environment.systemPackages = with pkgs; [
    xauth
    xwayland-satellite
  ];

  programs.ssh.setXAuthLocation = true;
}
