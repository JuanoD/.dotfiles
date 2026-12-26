{ den, inputs, ... }:
{
  den.aspects.packages = {
    includes = [ den.aspects.libre-menu-editor ];

    nixos =
      {
        lib,
        pkgs,
        config,
        ...
      }:
      {
        imports = [
          inputs.hex.nixosModules.hex
        ];

        services.flatpak.enable = true;
        systemd.services.flatpak-repo = {
          wantedBy = [ "multi-user.target" ];
          path = [ pkgs.flatpak ];
          script = ''
            flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
          '';
        };
        programs.fuse.enable = true;
        programs.appimage.enable = true;
        programs.appimage.binfmt = true;
        programs.appimage.package = pkgs.appimage-run.override {
          extraPkgs =
            pkgs: with pkgs; [
              webkitgtk_4_1
              libsoup_3
              libepoxy
            ];
        };
        environment.systemPackages = with pkgs; [
          gearlever
          peazip
          slack
          _1password-cli
          _1password-gui
          thunderbird
          # rustdesk # takes too long to build. just use appimage
          blender
          blockbench
          bottles
          dbeaver-bin
          gradia
          postman
          hoppscotch
          microsoft-edge
          mission-center
          strawberry
          onlyoffice-desktopeditors
          pixieditor
          pika-backup
          kanata
          piper
          podman-desktop
          prismlauncher
          # pureref
          qjackctl
          textpieces
          vlc
          avidemux
          handbrake
          # zellij
          zoom-us
          obsidian
          picard
          lmms-full
          kicad
          vscode.fhs
          deskflow
          pika-backup
          borgbackup
          # borgmatic # cannot install browser with nix. got it from uv
          kando
          postgresql
          gucharmap
          inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
        ];
        services.kanata = {
          enable = true;
          keyboards = {
            all = {
              extraDefCfg = ''linux-dev-names-exclude ("splitkb.com Aurora Sofle v2 rev1")'';
              config = builtins.readFile ./config.kbd;
            };
          };
        };
        programs.wireshark.enable = true;
        programs.obs-studio.enable = true;
        programs.hex.enable = true;
      };
  };
}
