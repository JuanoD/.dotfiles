{ inputs, ... }:
{
  den.aspects.secureBoot.nixos =
    { pkgs, lib, ... }:
    {
      imports = [
        inputs.lanzaboote.nixosModules.lanzaboote
      ];

      environment.systemPackages = [
        pkgs.sbctl
        pkgs.mokutil
      ];

      boot.loader.systemd-boot.enable = lib.mkForce false;
      boot.loader.efi.canTouchEfiVariables = true;

      boot.lanzaboote = {
        enable = true;
        autoGenerateKeys.enable = true;
        pkiBundle = "/var/lib/sbctl";
      };
      boot.plymouth.enable = true;
    };
}
