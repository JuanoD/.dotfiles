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
    "uas"
    "sd_mod"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-intel" ];
  boot.extraModulePackages = [ ];

  fileSystems."/" = {
    device = "/dev/mapper/luks-cff99257-92e3-427d-b6af-45e39701b5a4";
    fsType = "ext4";
  };

  boot.initrd.luks.devices."luks-cff99257-92e3-427d-b6af-45e39701b5a4".device =
    "/dev/disk/by-uuid/cff99257-92e3-427d-b6af-45e39701b5a4";

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/D14D-3811";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  swapDevices = [
    { device = "/dev/mapper/luks-47a7609a-8ed5-4597-aaad-f485f62acf42"; }
  ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
