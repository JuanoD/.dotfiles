{ den, inputs, ... }:
{
  den.aspects.gmk.includes = [
    den.aspects.shell
    den.aspects.ssh
    den.aspects.locale
    den.aspects.virt
  ];
  den.aspects.gmk.nixos =
    { pkgs, ... }:

    {
      imports = [
        ./_hardware-configuration.nix
      ];

      # Use the systemd-boot EFI boot loader.
      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;

      boot.kernelPackages = pkgs.linuxPackages_latest;

      networking.hostName = "gmk"; # Define your hostname.
      # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

      networking.networkmanager.enable = true;

      # Configure keymap in X11
      services.xserver.xkb = {
        layout = "latam";
        variant = "";
      };

      environment.systemPackages = with pkgs; [
        zed-editor
        borgbackup
      ];

      # DO NOT CHANGE https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
      system.stateVersion = "26.11"; # Did you read the comment?

    };
}
