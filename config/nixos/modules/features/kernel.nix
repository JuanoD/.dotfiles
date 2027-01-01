{ ... }:
{
  den.aspects.kernel.nixos =
    { pkgs, lib, ... }:
    {

      boot.kernelPackages = pkgs.linuxPackages_7_3; # go back to latest when the issues are fixed
      specialisation."latest".configuration = {
        environment.etc.specialisation.text = "latest";
        boot.kernelPackages = lib.mkForce pkgs.linuxPackages_latest;
      };
    };
}
