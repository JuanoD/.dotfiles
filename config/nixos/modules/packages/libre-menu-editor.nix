{
  self,
  ...
}:
let
  version = "1.10.5";
  # tag v${version}. To bump: update both values and refresh the hash by
  # building once with `hash = pkgs.lib.fakeHash` and copying the reported one.
  rev = "eaa64c45d62e5baeed7d979ca99be97b8bb6de96";
in
{
  perSystem =
    { pkgs, ... }:
    let
      inherit (pkgs) lib;
      python = pkgs.python3.withPackages (ps: [ ps.pygobject3 ]);
    in
    {
      packages.libre-menu-editor = pkgs.stdenv.mkDerivation {
        pname = "libre-menu-editor";
        inherit version;

        src = pkgs.fetchFromCodeberg {
          owner = "libre-menu-editor";
          repo = "libre-menu-editor";
          inherit rev;
          hash = "sha256-CO9T5SB/nqhyVDQ1qjNrNTYEn50ykcF1bQ/kCXmxCpI=";
        };

        nativeBuildInputs = with pkgs; [
          gobject-introspection
          makeWrapper
          wrapGAppsHook4
        ];

        buildInputs = with pkgs; [
          adwaita-icon-theme
          gtk4
          hicolor-icon-theme
          libadwaita
          python
          xdg-utils
        ];

        dontConfigure = true;
        dontBuild = true;

        # Same layout as `make install`, except that the bin symlink to
        # main.py is replaced by a wrapper: the interpreter has to be the
        # python that has PyGObject available.
        installPhase = ''
          runHook preInstall

          mkdir -p $out/bin $out/share
          cp -r export/share/* $out/share/
          cp -r libre-menu-editor $out/share/libre-menu-editor

          makeWrapper ${python}/bin/python3 $out/bin/libre-menu-editor \
            --add-flags $out/share/libre-menu-editor/main.py

          runHook postInstall
        '';

        # wrapGAppsHook4 takes care of GI_TYPELIB_PATH, the gsettings
        # schemas and the gdk-pixbuf loaders needed to render SVG icons.
        preFixup = ''
          # The icon browser and the launcher list are only as good as the
          # icons they can find, and wrapGAppsHook4 does not expose the
          # share directories of the buildInputs
          gappsWrapperArgs+=(--prefix XDG_DATA_DIRS : ${
            lib.makeSearchPath "share" [
              pkgs.adwaita-icon-theme
              pkgs.hicolor-icon-theme
            ]
          })
          # xdg-open is used to hand launchers to the default text editor
          gappsWrapperArgs+=(--prefix PATH : ${lib.makeBinPath [ pkgs.xdg-utils ]})
          # main.py calls os.getenv("LANG").split(...), which crashes when
          # LANG is unset, as it commonly is on NixOS
          gappsWrapperArgs+=(--set-default LANG C.UTF-8)
        '';

        meta = {
          description = "Editor for the .desktop launchers shown in your application menu";
          homepage = "https://codeberg.org/libre-menu-editor/libre-menu-editor";
          license = lib.licenses.gpl3Plus;
          mainProgram = "libre-menu-editor";
          platforms = lib.platforms.linux;
        };
      };
    };

  den.aspects.libre-menu-editor.nixos =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        self.packages.${pkgs.stdenv.hostPlatform.system}.libre-menu-editor
      ];
    };
}
