{ inputs, ... }:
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
      nix.settings.auto-optimise-store = true;
      nixpkgs.config.allowUnfree = true;
      programs.git.enable = true;
      environment.systemPackages = with pkgs; [
        nil
        nixd
        nixfmt
        helix
        inputs.mitos.packages.${pkgs.stdenv.hostPlatform.system}.default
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

      nix.settings = {
        extra-substituters = [ "https://nix-cache.duxlabs.dev" ];
        extra-trusted-public-keys = [
          "dux-1:lrBykuzHKu9F6WsCbK83C9/uOrfqUY1kflRZtrUcMF0="
          "juanod-nix-cache:fuyM/s36t15xAsGfqYy7OlNIBUYmhNbH2ln4UTpI4Z4="
        ];
      };
    };
}
