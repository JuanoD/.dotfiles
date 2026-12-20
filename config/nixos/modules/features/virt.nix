{ den, ... }:
{
  den.aspects.virt.nixos =
    { host, lib, ... }:
    lib.mkMerge [
      {
        virtualisation.docker = {
          enable = true;
          enableOnBoot = true;
        };

        virtualisation.podman = {
          enable = true;
          defaultNetwork.settings = {
            dns_enabled = true;
          };
        };

        virtualisation.libvirtd = {
          enable = true;
          qemu.swtpm.enable = true;
        };

        users.users.juanod.extraGroups = [
          "podman"
          "docker"
          "libvirtd"
        ];
      }
      (lib.mkIf (host.hasAspect den.aspects.niri) {
        programs.virt-manager.enable = true;
      })
    ];
}
