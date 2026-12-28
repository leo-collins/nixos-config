{ pkgs, ... }:

{
  home.packages = [
    # pkgs.ouch-rar can decompress .rar files
    # but is unfree so will be compiled locally
    pkgs.ouch
  ];

  # Set aliases
  home.shellAliases = {
    d = "ouch decompress";
    c = "ouch compress";
  };
}
