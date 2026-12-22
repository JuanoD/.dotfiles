{ den, ... }:
{
  den.aspects.juanod.includes = [
    den.batteries.define-user
    den.batteries.primary-user
    (den.batteries.user-shell "zsh")
    den.aspects.herdr
  ];

  # Account details that differ between machines.
  den.aspects."juanod@orbiter".user = {
    description = "Juan David Díaz P";
  };

  den.aspects."juanod@orbiter-ext".user.description = "juanod";
}
