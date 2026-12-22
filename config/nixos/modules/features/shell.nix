{ ... }:
{
  den.aspects.shell.nixos =
    { pkgs, ... }:
    {
      programs.zsh.enable = true;
      programs.zsh.ohMyZsh.enable = true;
      programs.zsh.autosuggestions.enable = true;
      programs.zsh.syntaxHighlighting.enable = true;
      programs.starship.enable = true;
      programs.television.enable = true;
      programs.lazygit.enable = true;
      programs.git.enable = true;
      programs.zoxide.enable = true;
      environment.systemPackages = with pkgs; [
        lazydocker
        yazi
        bottom
        ctop
        doggo
        kubie
        layerx
        kubectl
        rustup
        kotofetch
        wget
        unzip
        # troubleshootings stuff
        usbutils
        pciutils
      ];
      programs.nix-ld = {
        enable = true;
        libraries = with pkgs; [
        ];
      };

    };
}
