{ self, ... }:
{
  den.aspects.openmouse-rules.nixos =
    { pkgs, ... }:
    {
      services.udev.packages = [
        self.packages.${pkgs.stdenv.hostPlatform.system}.openmouse-udev-rules
      ];
    };

  perSystem =
    { pkgs, ... }:
    let
      installScript = pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/OpenMouse-Project/Desktop/main/install-linux.sh";
        hash = "sha256-IxLYHJC9BQKY6QPKaqg40Vg2SWyxJvQ+mA7r4A0Hv/c=";
      };
    in
    {
      packages.openmouse-udev-rules = pkgs.runCommand "openmouse-udev-rules" { } ''
        mkdir -p $out/lib/udev/rules.d

        # Extract the mouse helper from the install script.
        awk '
          /OPENMOUSE_UDEV_HELPER/ && /cat >/ { found=1; next }
          found && /^OPENMOUSE_UDEV_HELPER$/ { found=0; exit }
          found { print }
        ' ${installScript} > $out/lib/udev/openmouse-desktop-is-mouse

        # Extract the keyboard helper from the install script.
        awk '
          /OPENMOUSE_UDEV_HELPER_KEYBOARD/ && /cat >/ { found=1; next }
          found && /^OPENMOUSE_UDEV_HELPER_KEYBOARD$/ { found=0; exit }
          found { print }
        ' ${installScript} > $out/lib/udev/openmouse-desktop-is-keyboard

        chmod +x $out/lib/udev/openmouse-desktop-is-mouse
        chmod +x $out/lib/udev/openmouse-desktop-is-keyboard

        # Extract the udev rule template from the install script and patch it.
        # The script writes the rule via: sed "s|@ACCESS@|$access|" >"$1" <<'OPENMOUSE_UDEV_RULE'
        awk '
          /@ACCESS@.*OPENMOUSE_UDEV_RULE/ { found=1; next }
          found && /^OPENMOUSE_UDEV_RULE$/ { found=0; exit }
          found { print }
        ' ${installScript} \
          | sed \
            -e 's|@ACCESS@|TAG+="uaccess"|g' \
            -e "s|/bin/sh /etc/udev/openmouse-desktop-is-mouse|${pkgs.runtimeShell} $out/lib/udev/openmouse-desktop-is-mouse|g" \
            -e "s|/bin/sh /etc/udev/openmouse-desktop-is-keyboard|${pkgs.runtimeShell} $out/lib/udev/openmouse-desktop-is-keyboard|g" \
          > $out/lib/udev/rules.d/69-openmouse-desktop.rules
      '';
    };
}
