{
  host,
  lib,
  ...
}: {
  openwrt."${host}" = let
    hostAddr = "192.168.68.2";
    routerIP = "192.168.68.1";
  in {
    sopsSecrets = ./secrets.yaml;
    deploy.host = hostAddr;
    users.root.hashedPasswordSecret = "hashed_root_password";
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
        system = {
          system = [{notes._secret = "notes";}];
          # upstream for the rest of the network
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
              localise_queries = true;
              rebind_protection = true;
              rebind_localhost = true;
              local = "/lan/";
              domain = "lan";
              expandhosts = true;
              cachesize = "1000";
              authoritative = true;
              readethers = true;
              leasefile = "/tmp/dhcp.leases";
              resolvfile = "/tmp/resolv.conf.d/resolv.conf.auto";
              localservice = true;
              ednspacket_max = "1232";
              server = [routerIP];
            }
          ];
          dhcp = {
            lan = {
              interface = "lan";
              start = 100;
              limit = 150;
              leasetime = "12h";
              dhcpv4 = "server";
              ignore = true;
            };
            wan = {
              interface = "wan";
              ignore = true;
            };
          };
        };
        wireless = {
          wifi-device.radio0 = {
            type = "mac80211";
            path = "platform/soc/18000000.wifi";
            band = "2g";
            channel = "6";
            htmode = "HE20";
            cell_density = false;
            country = "GB";
            ldpc = false;
          };
          wifi-device.radio1 = {
            type = "mac80211";
            path = "platform/soc/18000000.wifi+1";
            band = "5g";
            channel = "44";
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
        network = {
          interface.loopback = {
            device = "lo";
            ipaddr = ["127.0.0.1/8"];
            proto = "static";
          };
          globals = [
            {
              ula_prefix = "fd52:c62b:48cf::/48";
              packet_steering = true;
              "dhcp_default_duid" = "000426fb8fd117ef4b7da6466d8980a05b4e";
            }
          ];
          interface.lan = {
            device = "br-lan";
            proto = "static";
            ip6assign = "60";
            gateway = routerIP;
            dns = routerIP;
            ipaddr = ["${hostAddr}/24"];
            multipath = "off";
            ports = ["eth1" "lan1" "lan2" "lan3" "lan4" "lan5"];
          };
          device = [
            {
              name = "br-lan";
              ports = ["lan1" "lan2" "lan3" "lan4" "lan5"];
              type = "bridge";
            }
            {
              name = "phy0-ap0";
              multicast_to_unicast = true;
            }
          ];
        };
      };
    };
  };
}
