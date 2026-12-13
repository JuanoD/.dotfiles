{ ... }:
{
  den.aspects.ssh.nixos = {
    services.openssh = {
      enable = true;
      openFirewall = true;
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "no";
        PermitEmptyPasswords = false;
        X11Forwarding = false;
      };
    };

    services.avahi = {
      enable = true;
      settings = {
        publish = {
          disable-publishing = false;
          publish-addresses = true;
        };
      };
      nssmdns4 = true;
    };
  };
}
