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
      programs.yazi.enable = true;
      programs.lazygit.enable = true;
      programs.git.enable = true;
      programs.zoxide.enable = true;
      environment.systemPackages = with pkgs; [
        lazydocker
      ];
      programs.nix-ld = {
        enable = true;
        libraries = with pkgs; [
        ];
      };

    };
}
