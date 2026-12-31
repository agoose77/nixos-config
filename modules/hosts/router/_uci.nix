{
  host,
  lib,
  ...
}: {
  openwrt."${host}" = let
    hostAddr = "192.168.68.1";
  in {
    sopsSecrets = ./secrets.yaml;
    deploy.host = hostAddr;
    users.root.hashedPasswordSecret = "hashed_root_password";

    deploySteps = {
      # dewclaw leaves the (world-readable) hash in /tmp
      rootPassword.apply = lib.mkAfter "rm -f /tmp/root_hash";
    };
    uci = {
      # Do not wipe this config if it already exists,
      # either because it's a pain to manage and/or it breaks things if we clobber it
      retain = [
        "ucitrack"
        "firewall"
        "luci"
        "rpcd"
        "attendedsysupgrade"
        "ubootenv"
      ];
      settings = {
        wireless = {
          wifi-device.radio0 = {
            type = "mac80211";
            path = "platform/soc/18000000.wifi";
            band = "2g";
            channel = "13";
            htmode = "HE20";
            cell_density = false;
            country = "GB";
            ldpc = false;
          };
          wifi-device.radio1 = {
            type = "mac80211";
            path = "platform/soc/18000000.wifi+1";
            band = "5g";
            channel = "157";
            country = "GB";
            cell_density = false;
            htmode = "HE80";
            short_gi_160 = false;
            vht160 = false;
          };
          wifi-iface.wifinet1 = {
            device = "radio1";
            mode = "ap";
            network = "lan";
            encryption = "psk2";
            ssid._secret = "ap_ssid";
            key._secret = "ap_password";
            ieee80211r = true;
            ft_over_ds = false;
            ft_psk_generate_local = true;
            ieee80211k = true;
          };
          wifi-iface.wifinet2 = {
            device = "radio0";
            mode = "ap";
            network = "lan";
            ssid._secret = "ap_ssid";
            encryption = "psk2";
            key._secret = "ap_password";
          };
        };
        sqm = {
          queue.eth1 = {
            enabled = true;
            interface = "pppoe-wan";
            download = 829440;
            upload = 92160;
            qdisc = "cake";
            script = "piece_of_cake.qos";
            linklayer = "ethernet";
            use_mq = false;
            debug_logging = false;
            verbosity = 5;
            overhead = 34;
            linklayer_advanced = true;
            tcMTU = 2047;
            tcTSIZE = 128;
            tcMPU = 68;
            linklayer_adaption_mechanism = "default";
          };
        };
        system = {
          system = [
            {
              hostname = host;
              timezone = "GMT0";
              zonename = "UTC";
              ttylogin = false;
              log_size = 128;
              urandom_seed = false;
              log_proto = "udp";
              conloglevel = 8;
              cronloglevel = 7;
            }
          ];
          timeserver.ntp = {
            server = map (i: "${toString i}.openwrt.pool.ntp.org") (lib.range 0 3);
            enable_server = true;
            interface = "lan";
          };
        };
        dhcp = {
          dnsmasq = [
            {
              domainneeded = true;
              boguspriv = true;
              filterwin2k = false;
              localise_queries = true;
              rebind_protection = true;
              rebind_localhost = true;
              local = "/lan/";
              domain = "lan";
              expandhosts = true;
              nonegcache = false;
              cachesize = "1000";
              authoritative = true;
              readethers = true;
              leasefile = "/tmp/dhcp.leases";
              resolvfile = "/tmp/resolv.conf.d/resolv.conf.auto";
              localservice = true;
              ednspacket_max = "1232";
              filter_aaaa = false;
              filter_a = false;
            }
          ];
          dhcp = {
            lan = {
              interface = "lan";
              start = 100;
              limit = 150;
              leasetime = "12h";
              dhcpv4 = "server";
              dhcpv6 = "server";
              ra = "server";
              ra_flags = ["managed-config" "other-config"];
              ra_preference = "medium";
            };
            wan = {
              interface = "wan";
              ignore = true;
            };
          };
          odhcpd.odhcpd = {
            leasefile = "/tmp/odhcpd.leases";
            leasetrigger = "/usr/sbin/odhcpd-update";
            loglevel = 4;
            piodir = "/tmp/odhcpd-piodir";
            hostsdir = "/tmp/hosts";
          };
          host = [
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
              mac = [{_secret = "kitchen_camera_mac";}];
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
              mac = [{_secret = "nixos_mac";}];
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
              mac = [{_secret = "hass_mac";}];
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
              mac = [{_secret = "annke_mac";}];
            }
            {
              name = "Zappi";
              ip = "192.168.68.208";
              mac = [{_secret = "zappi_mac";}];
            }
            {
              name = "Mu-so0164";
              ip = "192.168.68.127";
              mac = [{_secret = "muso_0164_mac";}];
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
        };
        network = {
          interface.loopback = {
            device = "lo";
            ipaddr = ["127.0.0.1/8"];
            proto = "static";
          };
          globals = [
            {
              ula_prefix = "fd61:785d:d25c::/48";
              packet_steering = true;
              "dhcp_default_duid" = "0004b73548fe0601493ca59b8b8d3317cff5";
            }
          ];
          interface.lan = {
            device = "br-lan";
            proto = "static";
            ip6assign = "60";
            ipaddr = ["${hostAddr}/24"];
            multipath = "off";
          };
          interface.wan = {
            proto = "ppoe";
            username._secret = "ppoe_username";
            password._secret = "ppoe_password";
            ipv6 = "auto";
            norelease = true;
            multipath = "off";
            device = "eth1";
            peerdns = false;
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
        };
      };
    };
  };
}
