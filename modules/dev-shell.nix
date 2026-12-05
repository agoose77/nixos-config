# modules/dev-shell.nix
{inputs, ...}: {
  perSystem = {
    pkgs,
    system,
    lib,
    ...
  }: {
    devShells.default = pkgs.mkShell {
      packages = [pkgs.sops pkgs._1password-cli];
    };
  };
}
