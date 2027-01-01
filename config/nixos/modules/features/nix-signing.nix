{ inputs, ... }:
{
  # Signs locally built store paths so other hosts can trust/substitute them.
  # The signing key is decrypted by sops-nix from secrets/signing.yaml.
  den.aspects.nix-signing.nixos =
    { config, ... }:
    {
      imports = [ inputs.sops-nix.nixosModules.sops ];

      sops = {
        defaultSopsFile = ../../secrets/signing.yaml;
        age.keyFile = "/home/juanod/.config/sops/age/keys.txt";
        secrets.nix-store-signing-key = {
          mode = "0400";
        };
      };

      nix.settings.secret-key-files = [
        config.sops.secrets.nix-store-signing-key.path
      ];
    };
}
