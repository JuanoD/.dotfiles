{ ... }:
{
  den.aspects.credentials.nixos =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        keepassxc
        rclone
        rclone-ui
      ];
    };
}
