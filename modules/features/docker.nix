{
  flake = {
    modules = {
      nixos.docker = {
        pkgs,
        lib,
        ...
      }: let
        socketPath = "/run/soci-snapshotter-grpc/soci-snapshotter-grpc.sock";
      in {
        # FUSE is required for lazy-mounting layers.
        boot.kernelModules = ["fuse"];

        systemd = let
          sociSnapshotter = let
            version = "0.16.1";
          in
            pkgs.fetchzip {
              url = "https://github.com/awslabs/soci-snapshotter/releases/download/v${version}/soci-snapshotter-${version}-linux-amd64-static.tar.gz";
              hash = "sha256-bTpKfRKMnVRjOwATI0JX6DEydIJTmiMDGajCWu69Njg=";
              stripRoot = false;
            };
        in {
          services.soci-snapshotter = {
            after = ["network.target"];
            before = ["containerd.service" "docker.service"];
            wantedBy = ["multi-user.target"];
            serviceConfig = {
              Type = "notify";
              Restart = "always";
              RestartSec = "5";
              ExecStart = "${sociSnapshotter}/soci-snapshotter-grpc --address ${socketPath}";
            };
          };
        };

        virtualisation.containerd = {
          enable = true;
          settings = {
            proxy_plugins.soci = {
              type = "snapshot";
              address = socketPath;

              exports = {
                address = "/run/soci-snapshotter-grpc/soci-snapshotter-grpc.sock";
                enable_remote_snapshot_annotations = "true";
                root = "/var/lib/soci-snapshotter-grpc/";
              };
            };

            plugins."io.containerd.transfer.v1.local".unpack_config = {
              platform = "linux/amd64";
              snapshotter = "soci";
            };
          };
        };
        virtualisation.docker = {
          enable = true;
          daemon.settings = {
            containerd = "/run/containerd/containerd.sock";
            containerd-namespace = "docker";
            containerd-plugins-namespace = "docker-plugins";
            features.containerd-snapshotter = true;
          };
        };
      };
    };
  };
}
