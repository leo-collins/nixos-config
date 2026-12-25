{ config, ... }:

{
  sops.secrets.sabnzbd_newshosting_username = {};

  sops.secrets.sabnzbd_newshosting_password = {};

  sops.templates."sabnzbd-newshosting.ini" = {
    owner = config.services.sabnzbd.user;
    group = config.services.sabnzbd.group;
    mode = "0400";  # only user `sabnzbd` can read
    restartUnits = [ "sabnzbd.service" ];  # restart the service if we change the secret
    content = ''
      [servers.newshosting]
      username = ${config.sops.placeholder.sabnzbd_newshosting_username}
      password = ${config.sops.placeholder.sabnzbd_newshosting_password}
    '';
  };

  services.sabnzbd = {
    enable = true;
    allowConfigWrite = true;
    openFirewall = true;
    group = "media";
    secretFiles = [
      config.sops.templates."sabnzbd-newshosting.ini".path
    ];

    settings = {
      misc = {
        bandwidth_max = "100MB/s";
        bandwidth_perc = 100;
        cache_limit = "1000M";
        direct_unpack_threads = 4;
        par2_threads = 0;
        host = "0.0.0.0";
        port = 8080;
        no_smart_dupes = 4;  # tag duplicate jobs
        propagation_delay = 5;
        permissions = "775";
        download_dir = "/tank/media/usenet/incomplete";
        complete_dir = "/tank/media/usenet/complete";
        nzb_backup_dir = "/tank/media/usenet/nzb-backup";
        direct_unpack = 1;
        unwanted_extensions = "ade, adp, app, application, appref-ms, asp, aspx, asx, bas, bat, bgi, cab, cer, chm, cmd, cnt, com, cpl, crt, csh, der, diagcab, exe, fxp, gadget, grp, hlp, hpj, hta, htc, inf, ins, iso, isp, its, jar, jnlp, js, jse, ksh, lnk, mad, maf, mag, mam, maq, mar, mas, mat, mau, mav, maw, mcf, mda, mdb, mde, mdt, mdw, mdz, msc, msh, msh1, msh2, mshxml, msh1xml, msh2xml, msi, msp, mst, msu, ops, osd, pcd, pif, pl, plg, prf, prg, printerexport, ps1, ps1xml, ps2, ps2xml, psc1, psc2, psd1, psdm1, pst, py, pyc, pyo, pyw, pyz, pyzw, reg, scf, scr, sct, shb, shs, sln, theme, tmp, url, vb, vbe, vbp, vbs, vcxproj, vhd, vhdx, vsmacros, vsw, webpnp, website, ws, wsc, wsf, wsh, xbap, xll, xnk";
        action_on_unwanted_extensions = 2;  # Fail job (move to history)
        inet_exposure = 5;
        host_whitelist = "sabnzbd.int.big-pigeon.com";
      };

      servers.newshosting = {
        displayname = "Newshosting";
        enable = true;
        host = "news.newshosting.com";
        name = "Newshosting";
        port = 563;
        ssl = true;
      };
    };
  };

  # Make newly created files be writable by `media`
  systemd.services.sabnzbd.serviceConfig.UMask = "0002";

  services.caddy.virtualHosts."sabnzbd.int.big-pigeon.com" = {
    useACMEHost = "int.big-pigeon.com";
    extraConfig = "reverse_proxy 127.0.0.1:8080";
  };
}
