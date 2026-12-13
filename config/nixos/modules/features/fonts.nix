{ ... }:
{
  den.aspects.fonts.nixos =
    { pkgs, ... }:
    {
      fonts = {
        enableDefaultPackages = true;
        packages = with pkgs; [
          nerd-fonts.caskaydia-cove
        ];

        fontconfig = {
          defaultFonts = {
            monospace = [
              "CaskaydiaCove Nerd Font Mono"
              "CaskaydiaCove NFM"
              "DejaVu Sans Mono"
            ];
          };
        };
      };
    };
}
