# wifi and firewall basics.
{ config, ... }:

{
  # network identity and firewall
  networking.networkmanager.enable = true;
  networking.networkmanager.ensureProfiles = {
    environmentFiles = [
      config.age.secrets.wifi.path
    ];
    profiles.telus = {
      connection = {
        id = "TELUS5457";
        type = "wifi";
        autoconnect = "true";
      };
      wifi = {
        ssid = "TELUS5457";
        mode = "infrastructure";
      };
      wifi-security = {
        key-mgmt = "wpa-psk";
        psk = "$TELUS_PSK";
      };
      ipv4.method = "auto";
      ipv6.method = "auto";
    };
  };

  networking.firewall.enable = true;

  # anti-spoofing shit
  boot.kernel.sysctl = {
    # hardening: strict reverse-path filtering for spoofed/martian sources.
    # (Docker used to force these to 0; nothing needs asymmetric routing now.)
    "net.ipv4.conf.all.rp_filter" = 1;
    "net.ipv4.conf.default.rp_filter" = 1;
    "net.ipv4.tcp_syncookies" = 1;
  };
}
