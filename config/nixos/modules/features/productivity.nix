{ ... }:
{
  den.aspects.productivity.nixos =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        scribus
        inkscape
        qdiskinfo
        zed-editor
        krita
        kdePackages.kdenlive
        localsend
        audacity
      ];
      programs.wireshark.enable = true;
    };
}
