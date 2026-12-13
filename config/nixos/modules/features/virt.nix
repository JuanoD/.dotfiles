{ ... }:
{
  den.aspects.virt.nixos = {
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
    programs.virt-manager.enable = true;

    users.users.juanod.extraGroups = [
      "podman"
      "docker"
      "libvirtd"
    ];
  };
}
