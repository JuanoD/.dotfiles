{ den, ... }:
{
  den.aspects.orbiter-ext.includes = [
    den.aspects.kernel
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
    den.aspects.audio
  ];
  den.aspects.orbiter-ext.nixos =
    { pkgs, ... }:
    {
      imports = [ ./_hardware.nix ];

      # Use the systemd-boot EFI boot loader.
      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;

      # Use latest kernel.
      boot.kernelPackages = pkgs.linuxPackages_latest;

      boot.initrd.luks.devices."luks-47a7609a-8ed5-4597-aaad-f485f62acf42".device =
        "/dev/disk/by-uuid/47a7609a-8ed5-4597-aaad-f485f62acf42";

      networking.networkmanager.enable = true;

      services.displayManager.gdm.enable = true;
      services.desktopManager.gnome.enable = true;

      services.printing.enable = true;

      environment.systemPackages = with pkgs; [
      ];

      system.stateVersion = "26.05"; # Did you read the comment?

    };
}
