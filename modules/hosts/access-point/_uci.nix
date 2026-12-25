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
        network = {
          interface.loopback = {
            device = "lo";
            ipaddr = ["127.0.0.1/8"];
            proto = "static";
          };
          globals = [
            {
              ula_prefix = "fd52:c62b:48cf::/48";
              packet_steering = "1";
              "dhcp_default_duid" = "000426fb8fd117ef4b7da6466d8980a05b4e";
            }
          ];
          interface.lan = {
            device = "br-lan";
            proto = "static";
            ip6assign = "60";
            gateway = "192.168.68.1";
            dns = "192.168.68.1";
            ipaddr = ["192.168.2/24"];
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
              multicast_to_unicast = "1";
            }
          ];
        };
      };
    };
  };
}
