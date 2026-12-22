{ self, ... }:
{
  den.aspects._8bitdo-rules.nixos = { pkgs, ... }: {
    services.udev.packages = [
      self.packages.${pkgs.stdenv.hostPlatform.system}.eightbitdo-udev-rules
    ];

  };
  perSystem =
    { pkgs, ... }:
    let
      # See https://github.com/soaresluciano/8BitDoFirmwareUpdaterLinux/blob/main/assets/71-8bitdo-boot.rules
      eightBitDoBootRules = ''
        # 8BitDo M30 Bluetooth gamepad
        SUBSYSTEM=="hidraw", ATTRS{idProduct}=="3208", ATTRS{idVendor}=="2dc8", TAG+="uaccess"
        SUBSYSTEM=="usb", ATTRS{idProduct}=="3208", ATTRS{idVendor}=="2dc8", TAG+="uaccess"

        # 8BitDo SN30/SF30 Pro gamepad
        SUBSYSTEM=="hidraw", ATTRS{idProduct}=="5750", ATTRS{idVendor}=="2dc8", TAG+="uaccess"
        SUBSYSTEM=="usb", ATTRS{idProduct}=="5750", ATTRS{idVendor}=="2dc8", TAG+="uaccess"


        # 8BitDo Adapter 2
        SUBSYSTEM=="hidraw", ATTRS{idProduct}=="3107", ATTRS{idVendor}=="2dc8", TAG+="uaccess"
        SUBSYSTEM=="usb", ATTRS{idProduct}=="3107", ATTRS{idVendor}=="2dc8", TAG+="uaccess"
      '';
    in
    {
      packages.eightbitdo-udev-rules = pkgs.runCommand "eightbitdo-udev-rules" { } ''
        mkdir -p $out/lib/udev/rules.d
        cat << EOF > $out/lib/udev/rules.d/71-8bitdo-boot.rules
        ${eightBitDoBootRules}
        EOF
      '';
    };
}
