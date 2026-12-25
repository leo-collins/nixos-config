{ ... }:

{
  services.aurral = {
    enable = true;
    openFirewall = true;
    port = 3010;
    directories = [
      "/tank/music"
      "/tank/music-downloads"
    ];
  };
}
