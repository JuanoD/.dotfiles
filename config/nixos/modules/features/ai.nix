{ den, ... }: {
  den.aspects.herdr.user =
    {
      pkgs,
      host,
      lib,
      ...
    }:
    {
      packages =
        with pkgs;
        [
          herdr
          herdr-core
        ]
        ++ lib.optionals (host.hasAspect den.aspects.niri) [ herdr-desktop ];
    };
}
