{ den, ... }:
{
  den.aspects.juanod.includes = [
    den.batteries.define-user
    den.batteries.primary-user
    (den.batteries.user-shell "zsh")
  ];

  den.aspects.herdr.nixos = { pkgs, ... }: {
    users.users.juanod.packages = with pkgs; [
      herdr
      herdr-core
      herdr-desktop
    ];
  };
  # Account details that differ between machines.
  den.aspects."juanod@orbiter".user = {
    description = "Juan David Díaz P";
  };
  den.aspects.orbiter.includes = [
    den.aspects.herdr
  ];
  den.aspects.starship.includes = [
    den.aspects.herdr
  ];

  den.aspects."juanod@orbiter-ext".user.description = "juanod";
}
