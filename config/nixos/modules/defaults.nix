{ ... }:
{
  # Shared defaults for every NixOS configuration, including hosts added
  # later. Individual hosts can still override them.
  den.default.nixos =
    { pkgs, ... }:
    {
      nix.settings.experimental-features = [
        "nix-command"
        "flakes"
      ];
      nixpkgs.config.allowUnfree = true;
      programs.git.enable = true;
      environment.systemPackages = with pkgs; [
        nil
        nixd
        nixfmt
        helix
        nix-inspect
        sops
        age
        bat
      ];
      programs.nh = {
        enable = true;
        clean.enable = true;
        clean.extraArgs = "--keep-since 4d --keep 3";
        flake = "/home/juanod/.config/nixos"; # sets NH_OS_FLAKE variable for you
      };
    };
}
