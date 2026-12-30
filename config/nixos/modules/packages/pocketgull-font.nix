{ ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      packages.pocketgull-font = pkgs.stdenvNoCC.mkDerivation  rec {
        pname = "pocketgull-font";
        version = "4.1.0";

        src = pkgs.fetchzip {
          url = "https://github.com/pocketgull-app/pocketgull-font/releases/download/v${version}/pocketgull-typeface-v${version}.zip";
          hash = "sha256-XtduWr738zSNDuHlE1bwReFys2apnx5EoA18WzzWu5c=";
          stripRoot = false;
        };

        dontBuild = true;

        installPhase = ''
          runHook preInstall

          install -Dm644 fonts/ttf/*.ttf -t "$out/share/fonts/truetype"

          runHook postInstall
        '';

        meta = {
          description = "PocketGull typeface family";
          homepage = "https://github.com/pocketgull-app/pocketgull-font";
          license = pkgs.lib.licenses.ofl;
          platforms = pkgs.lib.platforms.all;
        };
      };
    };
}
