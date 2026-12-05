{
  flake = {
    modules = {
      nixos.docker = {
        pkgs,
        lib,
        ...
      }: {
        virtualisation.docker = {
          enable = true;
        };
      };
    };
  };
}
