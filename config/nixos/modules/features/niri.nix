{ inputs, ... }:
{
  den.aspects.niri.nixos =
    { pkgs, lib, ... }:
    let
      system = pkgs.stdenv.hostPlatform.system;
      useFlakePackages = true;
      dms = inputs.dms.packages.${system}.default;
      dfiles = inputs.dfiles.packages.${system}.default;
      dux-greeter = inputs.dux-greeter.packages.${system}.default;
      dux-music = inputs.dux-music.packages.${system}.default;
    in
    {
      imports = [
        inputs.nixdatifier.nixosModules.default
        # inputs.dms.nixosModules.dms-shell
        # inputs.dux-greeter.nixosModules.default
        # inputs.dfiles.nixosModules.dux-files
      ];

      programs.niri = {
        enable = true;
        package = inputs.niri-git.packages.${pkgs.stdenv.hostPlatform.system}.default;
        useNautilus = false;
      };

      # NixOS generations, package diffs and flake updates in the tray
      programs.nixdatifier.enable = true;

      # greeter and sercrets service
      services.displayManager.dux-greeter = {
        enable = true;
        package = lib.mkIf useFlakePackages dux-greeter;
        compositor.name = "niri";
        configHome = "/home/juanod";

        # configFiles = [
        #   "/home/juanod/.config/dms/settings.json"
        #   "/home/juanod/.local/state/dms/session.json"
        # ];
      };
      users.users.juanod.extraGroups = [ "greeter" ];
      systemd.tmpfiles.rules = [
        "d /var/lib/dms-wallpapers 0755 juanod users - -"
      ];
      services.desktopManager.gnome.enable = lib.mkForce false;
      services.displayManager.gdm.enable = lib.mkForce false;
      services.gnome.gnome-keyring.enable = lib.mkForce false;
      services.oo7.enable = true;

      # dms
      programs.dux-shell = {
        enable = true;
        systemd = {
          enable = true;
        };
        package = lib.mkIf useFlakePackages dms;
      };
      # systemd.user.services.dms = {
      #   after = [ "niri.service" ];
      #   requisite = [ "niri.service" ];
      #   partOf = lib.mkForce [ "niri.service" ];
      #   unitConfig.ConditionEnvironment = "XDG_CURRENT_DESKTOP=niri";
      # };
      systemd.user.services."app-@autostart" = {
        overrideStrategy = "asDropin";
        unitConfig.After = [ "dms.service" ];
        enableDefaultPath = false;
      };

      environment.sessionVariables = {
        QT_QPA_PLATFORMTHEME = "qt6ct";
        QT_QPA_PLATFORMTHEME_QT6 = "qt6ct";
      };

      # packages
      networking.networkmanager.enable = true;
      hardware.bluetooth.enable = true;
      hardware.sane.enable = true;
      services.libinput.enable = true;
      hardware.opentabletdriver.enable = true;
      services.printing.enable = true;
      services.hardware.openrgb.enable = true;
      services.fwupd.enable = true;
      services.geoclue2.enable = true;
      services.power-profiles-daemon.enable = true;
      services.upower.enable = true;
      services.hardware.bolt.enable = true;
      services.udisks2.enable = true;
      services.colord.enable = true;
      programs.dux-files = {
        enable = true;
        package = lib.mkIf useFlakePackages dfiles;
        systemd = {
          enable = true;
          target = "graphical-session.target";
          restartIfChanged = true;
        };
        portal.enable = true;
      };
      xdg.portal = {
        enable = true;
        config.niri."org.freedesktop.impl.portal.FileChooser" = lib.mkForce "dfiles";
        config.niri."org.freedesktop.impl.portal.Secret" = lib.mkForce "oo7-portal";
        extraPortals = with pkgs; [
          xdg-desktop-portal-wlr
          xdg-desktop-portal-gtk
        ];
      };
      services.system-config-printer.enable = true;
      environment.systemPackages =
        with pkgs;
        [
          ffmpeg # dms needs it for video thumbnails
          inputs.firefox.packages.${pkgs.stdenv.hostPlatform.system}.firefox-devedition-bin
          xwayland-satellite
          wl-clipboard
          ghostty
          dux-calendar
          dux-music
          adw-gtk3
          qpwgraph
          pwvucontrol
          naps2
          xournalpp
          wlr-which-key
        ]
        # gnome packages
        ++ [
          baobab # free space
          loupe # image viewer
          decibels # audio
          snapshot # camera
          showtime # video
          gnome-calculator
          gnome-characters
          gnome-color-manager
          gnome-clocks
          gnome-font-viewer
          gnome-logs
          dconf-editor
          adwaita-icon-theme
        ]
        # kde packages
        ++ [
          kdePackages.filelight
          kdePackages.partitionmanager
          # https://github.com/nixos/nixpkgs/issues/489021
          (kdePackages.qt6ct.overrideAttrs (oldAttrs: {
            patches = (oldAttrs.patches or [ ]) ++ [ ./qt6ct-0.11.patch ];
            name = "qt6ct-kde";
          }))
          kdePackages.qtstyleplugin-kvantum
          libsForQt5.qt5ct
          libsForQt5.qtstyleplugin-kvantum
          kdePackages.discover
          kdePackages.okular
        ];
      programs.kdeconnect.enable = true;
      # gnome
      programs.gnome-disks.enable = true;
      programs.seahorse.enable = true;
      services.gnome.gnome-software.enable = true;
      services.gvfs.enable = true;
      security.polkit = {
        enable = true;
        enablePkexecWrapper = true;
      };

    };
  perSystem =
    { pkgs, ... }:
    {
      packages.niri = inputs.niri-git.packages.${pkgs.stdenv.hostPlatform.system}.default;
      packages.myNiri = inputs.wrapper-modules.wrappers.niri.wrap {
        inherit pkgs;
        settings = { };
      };
    };
}
