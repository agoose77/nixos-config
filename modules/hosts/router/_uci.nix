{host, ...}: {
  openwrt."${host}" = {
    sopsSecrets = ./secrets.yaml;
    uci = {
      # Do not wipe this config if it already exists,
      # either because it's a pain to manage and/or it breaks things if we clobber it
      retain = [
        "ucitrack"
        "firewall"
        "luci"
        "rpcd"
      ];
      settings = {
        system.system = [{notes._secret = "notes";}];

        dhcp.host = [
          {
            name = "AngusElectricBlanket";
            mac = [{_secret = "angus_electric_blanket_mac";}];
            ip = "192.168.68.53";
          }
          {
            name = "AngusElectricBlanket";
            mac = [{_secret = "angus_electric_blanket_mac";}];
            ip = "192.168.68.53";
          }
          {
            name = "AngusOfficeLights";
            mac = [{_secret = "angus_office_lights_mac";}];
            ip = "192.168.68.59";
          }
          {
            name = "ElliesElectricBlanket";
            mac = [{_secret = "ellies_electric_blanket_mac";}];
            ip = "192.168.68.74";
          }
          {
            name = "ElliesOfficeLights";
            mac = [{_secret = "ellies_office_lights_mac";}];
            ip = "192.168.68.65";
          }
          {
            name = "FrontDoorbell";
            mac = [{_secret = "front_doorbell_mac";}];
            ip = "192.168.68.56";
          }
          {
            name = "HallwayLights";
            mac = [{_secret = "hallway_lights_mac";}];
            ip = "192.168.68.50";
          }
          {
            name = "KitchenCamera";
            ip = "192.168.68.93";
            mac = [{_secret = "secret";}];
          }
          {
            name = "KitchenLights1";
            mac = [{_secret = "kitchen_lights_1_mac";}];
            ip = "192.168.68.51";
          }
          {
            name = "KitchenLights2";
            mac = [{_secret = "kitchen_lights_2_mac";}];
            ip = "192.168.68.80";
          }
          {
            name = "LowerGuestRoomBlinds";
            mac = [{_secret = "lower_guest_room_blinds_mac";}];
            ip = "192.168.68.71";
          }
          {
            name = "LowerGuestRoomLight";
            mac = [{_secret = "lower_guest_room_light_mac";}];
            ip = "192.168.68.58";
          }
          {
            name = "LowerLandingLights";
            mac = [{_secret = "lower_landing_lights_mac";}];
            ip = "192.168.68.69";
          }
          {
            name = "NixOS";
            mac = [{_secret = "nix_o_s_mac";}];
            ip = "192.168.68.75";
          }
          {
            name = "OfficeDesk";
            mac = [{_secret = "office_desk_mac";}];
            ip = "192.168.68.60";
          }
          {
            name = "Tado";
            mac = [{_secret = "tado_mac";}];
            ip = "192.168.68.81";
          }
          {
            name = "MasterBedroomLight";
            mac = [{_secret = "master_bedroom_light_mac";}];
            ip = "192.168.68.73";
          }
          {
            name = "UpperGuestRoomLight";
            mac = [{_secret = "upper_guest_room_light_mac";}];
            ip = "192.168.68.72";
          }
          {
            name = "UpperLandingLights";
            mac = [{_secret = "upper_landing_lights_mac";}];
            ip = "192.168.68.78";
          }
          {
            name = "WashingMachinePlug";
            mac = [{_secret = "washing_machine_plug_mac";}];
            ip = "192.168.68.62";
          }
          {
            name = "Hass";
            ip = "192.168.68.63";
            mac = [{_secret = "secret";}];
          }
          {
            name = "HallwayCamera";
            mac = [{_secret = "hallway_camera_mac";}];
            ip = "192.168.68.61";
          }
          {
            name = "DogFlapCover";
            mac = [{_secret = "dog_flap_cover_mac";}];
            ip = "192.168.68.100";
          }
          {
            name = "OctopusMini";
            mac = [{_secret = "octopus_mini_mac";}];
            ip = "192.168.68.86";
          }
          {
            name = "Dishwasher";
            mac = [{_secret = "dishwasher_mac";}];
            ip = "192.168.68.87";
          }
          {
            name = "ANNKE";
            ip = "192.168.68.176";
            mac = [{_secret = "secret";}];
            mac = [{_secret = "secret";}];
          }
          {
            name = "Zappi";
            ip = "192.168.68.208";
            mac = [{_secret = "secret";}];
          }
          {
            name = "Mu-so0164";
            ip = "192.168.68.127";
            mac = [{_secret = "secret";}];
          }
          {
            name = "LivingRoomFrontLight";
            mac = [{_secret = "living_room_front_light_mac";}];
            ip = "192.168.68.157";
          }
          {
            name = "LivingRoomBackLight";
            mac = [{_secret = "living_room_back_light_mac";}];
            ip = "192.168.68.240";
          }
          {
            name = "AreteTwo";
            mac = [{_secret = "arete_two_mac";}];
            ip = "192.168.68.195";
          }
        ];
        network = {
          interface.loopback = {
            device = "lo";
            ipaddr = ["127.0.0.1/8"];
            proto = "static";
          };
          globals = [
            {
              ula_prefix = "fd61:785d:d25c::/48";
              packet_steering = "1";
              "dhcp_default_duid" = "0004b73548fe0601493ca59b8b8d3317cff5";
            }
          ];
          interface.lan = {
            device = "br-lan";
            proto = "static";
            ip6assign = "60";
            ipaddr = ["192.168.1/24"];
            multipath = "off";
          };
          interface.wan = {
            proto = "ppoe";
            username._secret = "ppoe_username";
            password._secret = "ppoe_password";
            ipv6 = "auto";
            norelease = "1";
            multipath = "off";
            device = "eth1";
            peerdns = "0";
            dns = ["9.9.9.9"];
          };
          device = [
            {
              name = "br-lan";
              ports = ["lan1" "lan2" "lan3" "lan4" "lan5"];
              type = "bridge";
            }
            {
              name = "br-wan";
              type = "bridge";
            }
            {
              name = "phy0-ap0";
              multicast_to_unicast = "1";
            }
            {
              name = "eth0";
              mtu = "1500";
              mtu6 = "1500";
            }
          ];

          #       config globals 'globals'
          #	option dhcp_default_duid '0004b73548fe0601493ca59b8b8d3317cff5'
          #	option ula_prefix 'fd61:785d:d25c::/48'
          #	option packet_steering '1'
        };
      };
    };
  };
}
