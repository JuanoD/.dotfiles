{ ... }:
{
  den.aspects.vpn.nixos =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        pkgs.networkmanager-openvpn
        pkgs.openvpn
        pkgs.openvpn3
        pkgs.networkmanagerapplet
      ];
      networking.networkmanager = {
        enable = true;
        plugins = [
          pkgs.networkmanager-openvpn
        ];
      };
      # nm-applet is started by systemd-xdg-autostart-generator from the
      # desktop file shipped by networkmanagerapplet, not by nm-applet.service.
      # Shadow that file so it is installed but not auto-started.
      environment.etc."xdg/autostart/nm-applet.desktop".text = ''
        [Desktop Entry]
        Hidden=true
        X-systemd-skip=true
        X-GNOME-Autostart-enabled=false
      '';

      # Keep this too, in case something tries to start the unit directly.
      systemd.user.services.nm-applet.enable = false;
    };
}
