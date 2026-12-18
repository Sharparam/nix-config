{ __findFile, ... }:
{
  den.aspects.solaire = {
    includes = [
      <networking/networkd>
    ];

    nixos = {
      systemd.network = {
        # Match by MAC addresses so it doesn't depend on interface names
        networks = {
          # Public interface
          #
          # Interface name was `eth0` on Ubuntu, under NixOS it might be
          # enp1s0.
          #
          # IPv4: DHCP, gateway 172.31.1.1
          #
          # IPv6: static (no DHCPv6 or SLAAC on Hetzner)
          # Gateway fe80::1
          "10-wan" = {
            matchConfig.MACAddress = "92:00:0a:d2:7c:45";
            networkConfig = {
              DHCP = "ipv4";
              IPv6AcceptRA = false;
            };
            address = [ "2a01:4f9:c018:ebf5::1/64" ];
            routes = [ { Gateway = "fe80::1"; } ];
            linkConfig.RequiredForOnline = "routable";
          };

          # Private network (10.0.0.0/16)
          #
          # Interface name was `enp7s0` on Ubuntu.
          "20-private" = {
            matchConfig.MACAddress = "86:00:00:fc:df:26";
            networkConfig = {
              DHCP = "ipv4";
              IPv6AcceptRA = false;
            };
            dhcpV4Config = {
              UseMTU = true;
              UseGateway = false;
              UseDNS = false;
            };
            linkConfig.RequiredForOnline = "no";
          };
        };
      };
    };
  };
}
