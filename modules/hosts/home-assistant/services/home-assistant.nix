{
  flake.modules.nixos.home-assistant-home-assistant = {
    pkgs,
    lib,
    ...
  }: let
    components = {
      localthings = pkgs.fetchFromGitHub {
        owner = "mbillow";
        repo = "localthings";
        tag = "v0.43.0";
        hash = "sha256-AWDxsuzj+JcL7j9Q94Qn89Qp2+eLkMTTOP+hKW7Dcq0=";
      };
      openwrt = pkgs.fetchFromGitHub {
        owner = "FaserF";
        repo = "ha-openwrt";
        tag = "v2.4.2";
        hash = "sha256-OMVTsdYIZ0tCMOkZ7FpdA+TmyyMD0SmkQbVQoahJZXY=";
      };
      myenergi = pkgs.fetchFromGitHub {
        owner = "CJNE";
        repo = "ha-myenergi";
        tag = "0.2.0";
        hash = "sha256-ke3hqhchMopTRcUDTdOy5ZwkBkMNxh7OjyYoPqW2px8=";
      };
      frigate = pkgs.fetchFromGitHub {
        owner = "blakeblackshear";
        repo = "frigate-home-assistant-integration";
        tag = "v5.15.6";
        hash = "sha256-xh8+X4C6QCb2Y4fbo60xCX3QuXEktbopB2DbOTfzAhA=";
      };
      # Requires profile from another GitHub repo
      homeconnect_ws = pkgs.fetchFromGitHub {
        owner = "agoose77";
        repo = "homeconnect_local_home-assistant";
        rev = "4f6a3d27243d387ffea0efb2444da833fd4f8296";
        hash = "sha256-+KBoQLItNmhVH8wWqJMEFEzfVjggp4fbvQza5Eeo/+s=";
      };
      climate_template = pkgs.fetchFromGitHub {
        owner = "jcwillox";
        repo = "home-assistant-template-climate";
        tag = "v1.3.0";
        hash = "sha256-hWYYY0kt/RfdCyNR3skiYOyyQ7KF35Xbh8NczIDzr58=";
      };
      bermuda = pkgs.fetchFromGitHub {
        owner = "agittins";
        repo = "bermuda";
        tag = "v0.8.7";
        hash = "sha256-UY4Cd0yt7yAbsYHr+KsLUan3dJSv80hhEPRmoy+8nO4=";
      };
      octopus_energy = pkgs.fetchFromGitHub {
        owner = "BottlecapDave";
        repo = "HomeAssistant-OctopusEnergy";
        tag = "v19.2.1";
        hash = "sha256-KkQxLmp/5X/Z1WwklLzOCvL49Tn6ZinID2Rf2GZngXI=";
      };
      tuya_local = pkgs.fetchFromGitHub {
        owner = "make-all";
        repo = "tuya-local";
        tag = "2026.7.0";
        hash = "sha256-XShC71yQ6l0fYmlx0nR1WHE4ku95ghZ2RWCfzDDJKfc=";
      };
      ookla_speedtest = pkgs.fetchFromGitHub {
        owner = "soulripper13";
        repo = "home-assistant-speedtest-ookla";
        tag = "v3.1.2";
        hash = "sha256-MNgjHURKEHQ7D2WY0UjMrLj3s23+PDx0GQL9QDsd/e8=";
      };
      spook = let
        version = "4.0.1";
      in
        pkgs.applyPatches {
          name = "spook-patched";
          src = pkgs.fetchFromGitHub {
            owner = "frenck";
            repo = "spook";
            tag = "v${version}";
            hash = "sha256-0IihrhATgraGmuMRnrbGTUrtlXAR+CooENSIKSWIknY=";
          };
          postPatch = ''
            substituteInPlace \
              custom_components/spook/manifest.json --replace-fail \
              0.0.0 \
              ${version}
          '';
        };
      tplink_router = pkgs.fetchFromGitHub {
        owner = "AlexandrErohin";
        repo = "home-assistant-tplink-router";
        tag = "v2.19.0";
        hash = "sha256-YAUCcX5qdlJOD8qFR7I/B7bF4trTSy5K3Dmmwt5AmEs=";
      };
    };
    webResources = {
      advancedCameraCard = pkgs.fetchzip {
        url = "https://github.com/dermotduffy/advanced-camera-card/releases/download/v7.27.4/advanced-camera-card.zip";
        stripRoot = false;
        hash = "sha256-E1ejO/ZLaw4AUbj06jEiFdCjoM30PJQd1k57CYSjzUo=";
      };
      miniGraphCard = pkgs.fetchurl {
        url = "https://github.com/kalkih/mini-graph-card/releases/download/v0.13.0/mini-graph-card-bundle.js";
        hash = "sha256-TYuYbzzWk8D3dx0vVXQAi8OcRey0UK7AZ5BhUL4t+r0=";
      };
      materialYouTheme = pkgs.fetchFromGitHub {
        owner = "Nerwyn";
        repo = "material-you-theme";
        rev = "d6dca62b60005b3b6686d404fcccb483e700aea4";
        hash = "sha256-UxmVxUVCOE4ohD2l0bS/L9LZbEpX1b2Dd0q5jTNcFnc=";
      };
      materialYouUtilities = pkgs.fetchFromGitHub {
        owner = "Nerwyn";
        repo = "material-you-utilities";
        rev = "8cabf1d9b664d03c2eafff68c6d4bd885fffdb1f";
        hash = "sha256-SNt+R5407uDpbyoLZ8I50Fm0jC/Y797b3fi6cAZSF10=";
      };
    };
  in {
    # Open shelly port
    networking.firewall.allowedUDPPorts = [5683];
    networking.firewall.allowedTCPPorts = [8123];

    virtualisation.oci-containers.containers = let
      # For backups, we need to avoid mounting anything
      isBackup = false;
    in {
      home-assistant = {
        environment.TZ = "Europe/London";
        image = "ghcr.io/home-assistant/home-assistant:2026.12.2 "; # Warning: if the tag does not change, the image will not be updated
        extraOptions =
          [
            "--network=host"
            "--cap-add=NET_RAW"
            "--cap-add=NET_ADMIN"
          ]
          #"--device=/dev/ttyACM0:/dev/ttyACM0"  # Example, change this to match your own hardware
          ++ lib.optionals (!isBackup) [
            "--mount=type=tmpfs,destination=/config/www/snapshots"
          ];

        volumes =
          [
            "/run/dbus:/run/dbus:ro"
            "/etc/home-assistant:/config"
          ]
          ++ lib.optionals (!isBackup) (["${components.spook}/custom_components/spook/integrations/spook_inverse:/config/custom_components/spook_inverse"]
            ++ lib.attrsets.mapAttrsToList (name: drv: "${drv}/custom_components/${name}:/config/custom_components/${name}") components)
          ++ lib.optionals (!isBackup) [
            "${webResources.advancedCameraCard}/dist:/config/www/advancedCameraCard/"
            "${webResources.miniGraphCard}:/config/www/miniGraphCard/mini-graph-card-bundle.js"
            "${webResources.materialYouTheme}:/config/www/materialYouTheme/"
            "${webResources.materialYouUtilities}:/config/www/materialYouUtilities/"
            "${webResources.materialYouTheme}/themes/material_you.yaml:/config/themes/material_you.yaml"
          ];
      };
      matter-server = {
        image = "ghcr.io/matter-js/python-matter-server:stable"; # Warning: if the tag does not change, the image will not be updated
        extraOptions = [
          "--network=host"
          "--security-opt=apparmor=unconfined"
        ];
        volumes = [
          "/run/dbus:/run/dbus:ro"
          "/etc/matter-server:/data"
        ];
      };
    };
  };
}
