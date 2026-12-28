{ network, config, lib, ... }:

{
  services.crowdsec = {
    enable = true;
    autoUpdateService = true;

    hub.collections = [
      "crowdsecurity/linux"
    ];

    settings = {
      config.api.server = {
        listen_uri = "127.0.0.1:8086";
        online_client = {
          credentials_path =
            "/var/lib/crowdsec/data/online_api_credentials.yaml";
          sharing = true;
          pull = {
            community = true;
            blocklists = true;
          };
        };
      };

      # Read SSH logs
      acquisitions = [
        {
          source = "journalctl";
          journalctl_filter = [ "_SYSTEMD_UNIT=sshd.service" ];
          labels.type = "syslog";
        }
      ];
    };
  };

  # The bouncer enforces bans
  services.crowdsec-firewall-bouncer = {
    enable = true;
    registerBouncer.enable = true;
    settings.mode = "nftables";
  };

  # The bouncer module only filters input. Check forwarded WAN traffic too.
  networking.nftables.tables = let
    forward = family: setName: lib.mkAfter ''
      chain crowdsec-forward {
        type filter hook forward priority filter; policy accept;
        iifname "${config.networking.nat.externalInterface}" ${family} saddr @${setName} drop
      }
    '';
  in {
    crowdsec.content = forward "ip" "crowdsec-blacklists";
    crowdsec6.content = forward "ip6" "crowdsec6-blacklists";
  };

  # Exempt LAN and Tailscale addresses.
  systemd.services.crowdsec.postStart = ''
    cscli=${lib.getExe' config.services.crowdsec.package "cscli"}
    if "$cscli" allowlists inspect nixos-local-networks >/dev/null 2>&1; then
      "$cscli" allowlists delete nixos-local-networks
    fi
    "$cscli" allowlists create nixos-local-networks \
      --description "LAN and Tailscale networks managed by NixOS"
    "$cscli" allowlists add nixos-local-networks \
      ${network.networks.trusted.subnet} \
      100.64.0.0/10 \
      fd7a:115c:a1e0::/48
  '';

  # Restart enforcement after CrowdSec and its allowlist are ready.
  systemd.services.crowdsec-firewall-bouncer = {
    partOf = [ "crowdsec.service" ];
    serviceConfig = {
      Restart = "on-failure";
      RestartSec = "10s";
    };
  };

  # an nftables reload will clear crowdsec's blocked IP sets
  systemd.services.nftables.reloadIfChanged = lib.mkForce false;

  systemd.services.crowdsec-setup.serviceConfig = {
    Restart = "on-failure";
    RestartSec = "30s";
  };
}
