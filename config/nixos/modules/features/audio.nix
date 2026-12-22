{ den, ... }: {
  den.aspects.audio.nixos = { pkgs, ... }: {
    # Enable sound with pipewire.
    services.pulseaudio.enable = false;
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      jack.enable = true;
      wireplumber.enable = true;
      extraLv2Packages = [ pkgs.calf ];
      extraLadspaPackages = [ pkgs.rnnoise-plugin.ladspa ];
    };
  };
}
