{ den, inputs, ... }:
{
  den.aspects.orbiter.includes = [
    den.aspects.shell
    den.aspects.secureBoot
    den.aspects.nvidia
    den.aspects.nvidia-hybrid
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
  ];
  den.aspects.orbiter.nixos =
    { pkgs, ... }:
    {
      imports = [ ./_hardware-configuration.nix ];

      boot.kernelPackages = pkgs.linuxPackages_latest;

      environment.systemPackages = with pkgs; [
        inputs.firefox.packages.${pkgs.stdenv.hostPlatform.system}.firefox-devedition-bin
      ];

      boot.initrd.luks.devices."luks-434a993c-276e-4b1b-a6a8-55696f6c4c35".device =
        "/dev/disk/by-uuid/434a993c-276e-4b1b-a6a8-55696f6c4c35";

      networking.networkmanager.enable = true;

      # Configure keymap in X11
      services.xserver.xkb = {
        layout = "latam";
        variant = "";
      };

      services.printing.enable = true;
      services.hardware.openrgb.enable = true;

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
      };

      # DO NOT TOUCH https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion
      system.stateVersion = "26.11"; # Did you read the comment?

    };
}
