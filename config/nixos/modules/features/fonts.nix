{ self, ... }:
{
  den.aspects.fonts.nixos =
    { pkgs, ... }:
    let
      selfpkgs = self.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      fonts = {
        enableDefaultPackages = true;
        packages = with pkgs; [
          nerd-fonts.caskaydia-cove
          adwaita-fonts
          noto-fonts
          noto-fonts-cjk-sans
          noto-fonts-cjk-serif
          noto-fonts-color-emoji
          freefont_ttf
          dejavu_fonts
          selfpkgs.pocketgull-font
          selfpkgs.code2000-font
          selfpkgs.code2001-font
          selfpkgs.code2002-font
          selfpkgs.code20x3-font
          monaspace
          (symbola.overrideAttrs (_: {
            src = fetchzip {
              # https://fontlibrary.org/assets/downloads/symbola/cf81aeb303c13ce765877d31571dc5c7/symbola.zip
              url = "https://fontlibrary.org/api/catalogue/symbola/download";
              hash = "sha256-8381ePUWP87SYSePkGi7K+Dx6yrg9hymIX78dmo+BsQ=";
              extension = "zip";
              stripRoot = false;
            };
          }))
        ];

        # fontconfig = {
        #   defaultFonts = {
        #     monospace = [
        #       "CaskaydiaCove Nerd Font Mono"
        #       "CaskaydiaCove NFM"
        #       "Noto Sans Mono"
        #       "DejaVu Sans Mono"
        #       "FreeMono"
        #     ];
        #   };
        # };
      };
    };
}
