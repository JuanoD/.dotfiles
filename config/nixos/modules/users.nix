{ den, ... }:
{
  den.aspects.juanod.includes = [
    den.batteries.define-user
    den.batteries.primary-user
    (den.batteries.user-shell "zsh")
  ];

  # Account details that differ between machines.
  den.aspects."juanod@orbiter".user =
    { pkgs, ... }:
    {
      description = "Juan David Díaz P";
      packages = with pkgs; [
        herdr
        herdr-core
        herdr-desktop
      ];
    };
  den.aspects."juanod@orbiter-ext".user.description = "juanod";
}
