{ ... }:
{
  den.aspects.nvidia.nixos =
    {
      lib,
      pkgs,
      config,
      ...
    }:
    {
      hardware.graphics.enable = true;
      services.xserver.videoDrivers = [
        "modesetting"
        "nvidia"
      ];
      # boot.initrd.kernelModules = [
      #   "nvidia"
      #   "nvidia_modeset"
      #   "nvidia_drm"
      # ];
      # boot.kernelModules = [ "nvidia_uvm" ];

      hardware.nvidia = {
        # open = false;
        open = true;
        modesetting.enable = true;
        powerManagement.enable = false;
        powerManagement.finegrained = false;
        nvidiaSettings = true;
        package = config.boot.kernelPackages.nvidiaPackages.stable;
      };
      hardware.nvidia.prime = {
        offload.enable = true;
        offload.enableOffloadCmd = true;
        intelBusId = "PCI:0@0:2:0"; # 0000:00:02.0 VGA compatible controller: Intel Corporation Raptor Lake-S UHD Graphics (rev 04)
        nvidiaBusId = "PCI:1@0:0:0"; # 0000:01:00.0 VGA compatible controller: NVIDIA Corporation GB206M [GeForce RTX 5070 Max-Q / Mobile] (rev a1)
      };

    };
}
