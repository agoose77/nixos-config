{
  flake = {
    modules = {
      nixos.soci = {
        pkgs,
        lib,
        ...
      }: {
        systemd.services.soci-snapshotter = let
          sociSnapshotter = let
            version = "0.16.1";
          in
            pkgs.fetchurl {
              url = "https://github.com/awslabs/soci-snapshotter/releases/download/${version}/soci-snapshotter-${version}-linux-amd64-static.tar.gz";
              hash = "sha256-TYuYbzzWk8D3dx0vVXQAi8OcRey0UK7AZ5BhUL4t+r0=";
            };
        in {
          after = ["network.target"];
          before = ["containerd.service" "docker.service"];
          wantedBy = ["multi-user.target"];
          serviceConfig = {
            Type = "notify";
            Restart = "always";
            RestartSec = "5";
            ExecStart = "${sociSnapshotter}/soci-snapshotter-grpc --address fd://";
          };
        };
      };
    };
  };
}
