# Cloudflare DNS, but only once the network is fully online.
# New connections start on DHCP DNS so captive portals can load.
{ pkgs, ... }:

{
  networking.networkmanager.settings.connectivity = {
    uri = "http://nmcheck.gnome.org/check_network_status.txt";
    response = "NetworkManager is online";
    interval = 60;
  };

  networking.networkmanager.dispatcherScripts = [
    {
      type = "basic";
      source = pkgs.writeShellScript "cloudflare-dns" ''
        case "$2" in up|connectivity-change) ;; *) exit 0 ;; esac

        nmcli=${pkgs.networkmanager}/bin/nmcli
        state=$($nmcli networking connectivity check)

        $nmcli -t -f DEVICE,TYPE,STATE device | while IFS=: read -r dev type status; do
          case "$type:$status" in wifi:connected|ethernet:connected) ;; *) continue ;; esac

          if [ "$state" = full ]; then
            # skip networks that block Cloudflare
            ${pkgs.dnsutils}/bin/dig +time=2 +tries=1 @1.1.1.2 cloudflare.com >/dev/null || continue
            $nmcli device modify "$dev" \
              ipv4.ignore-auto-dns yes ipv4.dns "1.1.1.2 1.0.0.2" \
              ipv6.ignore-auto-dns yes ipv6.dns "2606:4700:4700::1112 2606:4700:4700::1002"
          elif [ "$state" = portal ] || [ "$state" = limited ]; then
            # drop the override, back to the network's own DNS
            $nmcli device reapply "$dev"
          fi
        done
      '';
    }
  ];

  # login page in a throwaway browser that uses the network's own DNS
  programs.captive-browser = {
    enable = true;
    interface = "wlo1";
    # read the DHCP lease, so the Cloudflare override can't leak in
    dhcp-dns = "${pkgs.networkmanager}/bin/nmcli -f DHCP4 dev show wlo1 | ${pkgs.gnugrep}/bin/grep domain_name_servers";
    # same flags as the module default, but with ungoogled-chromium
    browser = builtins.concatStringsSep " " [
      ''env XDG_CONFIG_HOME="$PREV_CONFIG_HOME"''
      "${pkgs.ungoogled-chromium}/bin/chromium"
      "--user-data-dir=\${XDG_DATA_HOME:-$HOME/.local/share}/chromium-captive"
      ''--proxy-server="socks5://$PROXY"''
      ''--proxy-bypass-list="<-loopback>"''
      "--no-first-run"
      "--disable-extensions"
      "--disable-sync"
      "--app=http://nossl.sh/"
      "--class=captive-browser"
      "--name=captive-browser"
    ];
  };
}
