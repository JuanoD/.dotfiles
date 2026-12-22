{ den, inputs, ... }:
{
  den.aspects.starship.includes = [
    den.aspects.shell
    den.aspects.secureBoot
    den.aspects.nvidia
    den.aspects.niri
    den.aspects.ssh
    den.aspects.vpn
    den.aspects.productivity
    den.aspects.packages
    den.aspects.locale
    den.aspects.gaming
    den.aspects.credentials
    den.aspects.virt
    den.aspects.fonts
    den.aspects._8bitdo-rules
  ];
  den.aspects.starship.nixos =
    { pkgs, ... }:
    {
      imports = [
        # Include the results of the hardware scan.
        ./_hardware-configuration.nix
      ];

      boot.kernelPackages = pkgs.linuxPackages_latest;

      boot.kernelModules = [ "ntfs3" ];

      environment.systemPackages = with pkgs; [
        inputs.firefox.packages.${pkgs.stdenv.hostPlatform.system}.firefox-devedition-bin
      ];

      boot.initrd.luks.devices."luks-643cc907-2c4c-41ad-8eb9-03cc523b8353".device =
        "/dev/disk/by-uuid/643cc907-2c4c-41ad-8eb9-03cc523b8353";

      fileSystems."/mnt/d" = {
        device = "/dev/disk/by-uuid/D016374416372ABC";
        fsType = "ntfs3";
        options = [
          "nosuid"
          "nodev"
          "nofail"
          "x-gvfs-show"
          "x-gvfs-name=D"
        ];
      };

      networking.networkmanager.enable = true;

      services.xserver.xkb = {
        layout = "latam";
        variant = "";
      };

      services.printing.enable = true;

      # Enable sound with pipewire.
      services.pulseaudio.enable = false;
      security.rtkit.enable = true;
      services.pipewire = {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        pulse.enable = true;
        jack.enable = true;
        wireplumber.enable = true;
        extraLv2Packages = [ pkgs.calf ];
        extraLadspaPackages = [ pkgs.rnnoise-plugin.ladspa ];
      };

      # DO NOT TOUCH https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion
      system.stateVersion = "26.11"; # Did you read the comment?

    };
}
