{ inputs, ... }:
{
  den.aspects.gaming.nixos =
    { pkgs, ... }:
    let
      # `nixpkgs.config.allowUnfree` only applies to the default `pkgs`, so the
      # unstable instance needs its own config to evaluate unfree packages.
      unstable = import inputs.nixpkgs-unstable {
        inherit (pkgs.stdenv.hostPlatform) system;
        config.allowUnfree = true;
      };
    in
    {
      programs.steam.enable = true;
      environment.systemPackages = with pkgs; [
        protonup-qt
        protontricks
        ludusavi
        unstable.discord
        r2modman
        lutris-free
        wineWow64Packages.wayland
        icoutils
        # wine-wayland
        winetricks
        mangohud
        gamemode
      ];
    };
}
