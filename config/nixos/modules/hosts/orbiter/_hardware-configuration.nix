# Plain NixOS module. The leading `_` keeps import-tree from loading this as a
# Den module; the host imports it from its own `nixos` configuration.
{
  config,
  lib,
  pkgs,
  modulesPath,
  ...
}:

{

  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "nvme"
    "usbhid"
    "usb_storage"
    "sd_mod"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-intel" ];
  boot.extraModulePackages = [ ];

  fileSystems."/" = {
    device = "/dev/mapper/luks-0b58d190-ca2d-4c6b-8796-30e03fb765f2";
    fsType = "ext4";
  };

  boot.initrd.luks.devices."luks-0b58d190-ca2d-4c6b-8796-30e03fb765f2".device =
    "/dev/disk/by-uuid/0b58d190-ca2d-4c6b-8796-30e03fb765f2";

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/FAA1-6AB3";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  swapDevices = [
    { device = "/dev/mapper/luks-434a993c-276e-4b1b-a6a8-55696f6c4c35"; }
  ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
