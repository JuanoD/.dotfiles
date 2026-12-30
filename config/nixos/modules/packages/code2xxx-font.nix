{ inputs, ... }:
{
  perSystem =
    { system, ... }:
    let
      fontPackages = [
        "code2000-font"
        "code2001-font"
        "code2002-font"
        "code20x3-font"
      ];

      pkgs = import inputs.nixpkgs {
        inherit system;
        config.allowUnfreePredicate = pkg: builtins.elem (pkg.pname or null) fontPackages;
      };

      mkCode2001Font =
        {
          pname,
          version,
          url,
          hash,
          fontFile,
          description,
          homepage,
        }:
        pkgs.stdenvNoCC.mkDerivation {
          inherit pname version;

          src = pkgs.fetchzip {
            inherit url hash;
            extension = "zip";
            stripRoot = false;
          };

          dontBuild = true;

          installPhase = ''
            runHook preInstall

            install -Dm644 ${fontFile} -t "$out/share/fonts/truetype"

            runHook postInstall
          '';

          meta = {
            inherit description homepage;
            license = pkgs.lib.licenses.unfree;
            platforms = pkgs.lib.platforms.all;
          };
        };
    in
    {
      packages = {
        code2000-font = mkCode2001Font {
          pname = "code2000-font";
          version = "1.176";

          url = "https://code2001.com/CODE2000.ZIP";
          hash = "sha256-mq9xaMMbj8KYfxEoW1lup3mVJ9wYo/47plkXJyCbt0I=";
          fontFile = "CODE2000.TTF";

          description = "Unicode font covering the Basic Multilingual Plane";
          homepage = "https://www.code2001.com/code2000_page.htm";
        };

        code2001-font = mkCode2001Font {
          pname = "code2001-font";
          version = "0.922";

          url = "http://www.code2001.com/CODE2001.ZIP";
          hash = "sha256-ewtXnPr4dkBVoA035gYz8N/yDlmPqZwnsukAmTCPTM8=";
          fontFile = "CODE2001.TTF";

          description = "Unicode font covering Plane 1, an extension of Code2000";
          homepage = "https://www.code2001.com/code2001.htm";
        };

        code2002-font = mkCode2001Font {
          pname = "code2002-font";
          version = "0.922";

          url = "https://www.code2001.com/CODE2002.ZIP";
          hash = "sha256-jaPCgZdvQit0VmpuD9wirk0V8RbAlAtdYhIIEvt+FeM=";
          fontFile = "CODE2002.TTF";

          description = "Experimental Unicode font covering Plane 2";
          homepage = "https://www.code2001.com/Code2002_page.htm";
        };

        code20x3-font = mkCode2001Font {
          pname = "code20x3-font";
          version = "0.904";

          url = "https://www.code2001.com/CODE20X3.ZIP";
          hash = "sha256-lrl8rUFBP4J1W8NfPLzAFW+aOWklNSqeGiIcgL6fX8w=";
          fontFile = "CODE20X3.TTF";

          description = "Unicode font covering CJK Extension G and H";
          homepage = "https://www.code2001.com/Code20X3_page.htm";
        };
      };
    };
}
