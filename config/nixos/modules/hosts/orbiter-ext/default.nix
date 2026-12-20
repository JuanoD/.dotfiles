{ den, ... }:
{
  den.aspects.orbiter-ext.includes = [
    den.aspects.shell
    den.aspects.secureBoot
    den.aspects.nvidia
    den.aspects.nvidia-hybrid
    den.aspects.niri
    den.aspects.ssh
    den.aspects.vpn
    den.aspects.productivity
    den.aspects.packages
  ];
}
