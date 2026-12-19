{ ... }:

{
  sops.defaultSopsFile = ../../secrets/little-pigeon.yaml;
  sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
}
