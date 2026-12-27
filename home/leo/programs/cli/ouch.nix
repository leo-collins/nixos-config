{ pkgs, ... }:

{
  home.packages = [ pkgs.ouch-rar ];

  # Set aliases
  home.shellAliases = {
    d = "ouch decompress";
    c = "ouch compress";
  };
}
