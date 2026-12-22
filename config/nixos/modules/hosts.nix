{ den, ... }:
{
  den.hosts.x86_64-linux = {
    orbiter.users.juanod = { };
    orbiter-ext.users.juanod = { };
    starship.users.juanod = { };
    gmk.users.juanod = { };
  };

  # Each host takes its hostname from its declaration.
  den.schema.host.includes = [ den.batteries.hostname ];
}
