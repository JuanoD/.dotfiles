{ ... }:
{
  den.aspects.nvidia.nixos =
    { ... }:
    {
      hardware.graphics.enable = true;
      services.xserver.videoDrivers = [ "nvidia" ];

      hardware.nvidia = {
        open = true;
        modesetting.enable = true;
        nvidiaSettings = true;
        branch = "stable";
        powerManagement.enable = true;
      };

      # Early KMS: the driver is loaded before plymouth, the LUKS prompt and the greeter.
      boot.initrd.kernelModules = [
        "nvidia"
        "nvidia_modeset"
        "nvidia_drm"
      ];

      # nvidia-vaapi-driver decodes inside Firefox's RDD process, which the sandbox blocks.
      environment.sessionVariables.MOZ_DISABLE_RDD_SANDBOX = "1";
    };

  # Hybrid graphics: the iGPU drives the display, the NVIDIA GPU renders on demand.
  den.aspects.nvidia-hybrid.nixos =
    { pkgs, ... }:
    {
      # Without iHD, libva probes the Intel GPU, finds nothing and never reaches the NVIDIA decoder.
      hardware.graphics.extraPackages = [ pkgs.intel-media-driver ];

      hardware.nvidia.prime = {
        offload.enable = true;
        offload.enableOffloadCmd = true;
        intelBusId = "PCI:0@0:2:0"; # 0000:00:02.0 Intel Raptor Lake-S UHD Graphics
        nvidiaBusId = "PCI:1@0:0:0"; # 0000:01:00.0 NVIDIA GB206M [GeForce RTX 5070 Max-Q / Mobile]
      };
    };
}
