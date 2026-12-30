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
    den.aspects.audio
  ];
  den.aspects.orbiter.nixos =
    { pkgs, lib, ... }:
    {
      imports = [ ./_hardware-configuration.nix ];

      boot.kernelPackages = pkgs.linuxPackages_7_3; # go back to latest when the issues are fixed
      specialisation."latest".configuration = {
        environment.etc.specialisation.text = "latest";
        boot.kernelPackages = lib.mkForce pkgs.linuxPackages_latest;
      };

      environment.systemPackages = with pkgs; [
      ];

      boot.initrd.luks.devices."luks-434a993c-276e-4b1b-a6a8-55696f6c4c35".device =
        "/dev/disk/by-uuid/434a993c-276e-4b1b-a6a8-55696f6c4c35";
      # boot.resumeDevice = "/dev/dm-0";

      # DO NOT TOUCH https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion
      system.stateVersion = "26.11"; # Did you read the comment?

    };
}
