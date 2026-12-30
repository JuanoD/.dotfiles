{ ... }:
{
  den.aspects.shell.nixos =
    { pkgs, ... }:
    {
      programs.zsh.enable = true;
      programs.zsh.ohMyZsh.enable = true;
      programs.zsh.ohMyZsh.plugins = [ "git-auto-fetch" ];
      programs.zsh.autosuggestions.enable = true;
      programs.zsh.syntaxHighlighting.enable = true;
      programs.starship.enable = true;
      programs.television.enable = true;
      programs.lazygit.enable = true;
      programs.git.enable = true;
      programs.zoxide.enable = true;
      environment.systemPackages = with pkgs; [
        nushell
        eza
        fd
        lazydocker
        yazi
        bottom
        ctop
        doggo
        kubie
        layerx
        kubectl
        fblog
        rustup
        clang # needed by rust for the linker. gcc should also work
        kotofetch
        pay-respects
        wget
        unzip
        jq
        yq-go
        # troubleshootings stuff
        usbutils
        pciutils
      ];
      programs.nix-ld = {
        enable = true;
        libraries = with pkgs; [
          openssl_4_1
        ];
      };

    };
}
