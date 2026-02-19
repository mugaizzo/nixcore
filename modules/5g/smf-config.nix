{
  lib,
  pkgs,
  config,
  ...
}: let
  cfg = config.smf;
  open5gsCfg = config.open5gs;
  yamlFormat = pkgs.formats.yaml {};
in {
  options.smf = {
    generated = lib.mkOption {
      type = lib.types.path;
      description = "Path to generated config.yaml";
    };

    logger = {
      file = {
        path = lib.mkOption {
          type = lib.types.str;
          default = "/var/log/open5gs/smf.log";
          description = ''
            Path to the SMF log file.

            This specifies where the SMF (Session Management Function) will write its logs.
          '';
          example = "/var/log/open5gs/smf.log";
        };
      };

      level = lib.mkOption {
        type = lib.types.nullOr (lib.types.enum ["fatal" "error" "warn" "info" "debug" "trace"]);
        default = null;
        description = ''
          Log level for the SMF.

          Controls the verbosity of logging output:
          - `fatal`: Only log fatal errors
          - `error`: Log errors and fatal messages
          - `warn`: Log warnings, errors, and fatal messages
          - `info`: Default level, includes informational messages
          - `debug`: Verbose logging for debugging
          - `trace`: Most verbose logging level
        '';
        example = "debug";
      };
    };

    global = {
      max = {
        ue = lib.mkOption {
          type = lib.types.ints.positive;
          default = 1024;
          description = ''
            Maximum number of User Equipment (UE) connections.

            The number of UE can be increased depending on available memory size.
            Each UE connection consumes system resources, so this should be tuned
            based on your hardware capabilities.
          '';
          example = 2048;
        };

        peer = lib.mkOption {
          type = lib.types.nullOr lib.types.ints.positive;
          default = null;
          description = ''
            Maximum number of peer connections.

            This limits the number of simultaneous peer connections the SMF can maintain.
          '';
          example = 64;
        };
      };
    };

    sbi = {
      server = {
        address = lib.mkOption {
          type = lib.types.str;
          default = "127.0.0.4";
          description = ''
            SBI (Service Based Interface) server address.

            This is the address where the SMF's SBI server will listen for connections.
          '';
          example = "smf.5gc.mnc001.mcc001.3gppnetwork.org";
        };

        port = lib.mkOption {
          type = lib.types.nullOr lib.types.port;
          default = 7777;
          description = ''
            SBI server port.

            The port number where the SMF's SBI server will listen for connections.
          '';
          example = 7777;
        };
      };

      client = {
        nrf = {
          uri = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = ''
              NRF (Network Repository Function) URI.

              If specified, the SMF will register with and discover services through the NRF.
              Leave null to disable direct NRF connection (useful when using SCP).
            '';
            example = "http://127.0.0.10:7777";
          };
        };

        scp = {
          uri = lib.mkOption {
            type = lib.types.str;
            default = "http://127.0.0.200:7777";
            description = ''
              SCP (Service Communication Proxy) URI.

              The SMF will route service discovery and communication through this SCP.
              This is an alternative to direct NRF communication.
            '';
            example = "http://scp.5gc.mnc070.mcc999.3gppnetwork.org:7777";
          };
        };
      };
    };

    pfcp = {
      server = lib.mkOption {
        type = lib.types.listOf (lib.types.submodule {
          options = {
            address = lib.mkOption {
              type = lib.types.str;
              description = ''
                PFCP (Packet Forwarding Control Protocol) server address.

                The address where the SMF's PFCP server will listen for connections from UPFs.
              '';
              example = "127.0.0.4";
            };
          };
        });
        default = [
          {address = "127.0.0.4";}
        ];
        description = ''
          Server Addresses
        '';
        example = [
          {address = "127.0.0.4";}
        ];
      };

      client = {
        upf = lib.mkOption {
          type = lib.types.listOf (lib.types.submodule {
            options = {
              address = lib.mkOption {
                type = lib.types.str;
                description = ''
                  UPF (User Plane Function) address.

                  The address of the UPF that this SMF will control via PFCP.
                '';
                example = "192.168.0.7";
              };
            };
          });
          default = [{address = "127.0.0.7";}];
          description = ''
            List of UPF (User Plane Function) addresses.

            The addresses of the UPFs that this SMF will control via PFCP.
          '';
          example = [{address = "192.168.0.7";}];
        };
      };
    };

    gtpc = {
      server = {
        address = lib.mkOption {
          type = lib.types.str;
          default = "127.0.0.4";
          description = ''
            GTP-C (GPRS Tunneling Protocol Control) server address.

            Used for control plane signaling in the core network.
          '';
          example = "192.168.0.4";
        };
      };
    };

    gtpu = {
      server = {
        address = lib.mkOption {
          type = lib.types.str;
          default = "127.0.0.4";
          description = ''
            GTP-U (GPRS Tunneling Protocol User) server address.

            Used for user plane data forwarding.
          '';
          example = "192.168.0.4";
        };
      };
    };

    metrics = {
      server = {
        address = lib.mkOption {
          type = lib.types.str;
          default = "127.0.0.4";
          description = ''
            Metrics server address.

            Address where Prometheus-compatible metrics will be exposed.
          '';
          example = "0.0.0.0";
        };

        port = lib.mkOption {
          type = lib.types.port;
          default = 9090;
          description = ''
            Metrics server port.

            Port where Prometheus-compatible metrics will be exposed.
          '';
          example = 9091;
        };
      };
    };

    session = lib.mkOption {
      type = lib.types.listOf (lib.types.submodule {
        options = {
          subnet = lib.mkOption {
            type = lib.types.str;
            description = ''
              IP subnet for UE sessions.

              Defines the IP address range that will be allocated to user equipment.
              Supports both IPv4 and IPv6 CIDR notation.
            '';
            example = "10.45.0.0/16";
          };

          gateway = lib.mkOption {
            type = lib.types.str;
            description = ''
              Gateway IP address for the session subnet.

              This is the gateway address that UE devices will use for the corresponding subnet.
            '';
            example = "10.45.0.1";
          };
        };
      });
      default = [
        {
          subnet = "10.45.0.0/16";
          gateway = "10.45.0.1";
        }
        {
          subnet = "2001:db8:cafe::/48";
          gateway = "2001:db8:cafe::1";
        }
      ];
      description = ''
        Session configuration for UE IP address allocation.

        Defines one or more IP subnets and their gateways for allocating
        IP addresses to user equipment during PDU session establishment.
      '';
    };

    dns = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        "8.8.8.8"
        "8.8.4.4"
        "2001:4860:4860::8888"
        "2001:4860:4860::8844"
      ];
      description = ''
        DNS servers for UE sessions.

        List of DNS server addresses that will be provided to user equipment.
        Supports both IPv4 and IPv6 addresses.
      '';
      example = ["1.1.1.1" "1.0.0.1"];
    };

    mtu = lib.mkOption {
      type = lib.types.ints.positive;
      default = 1400;
      description = ''
        Maximum Transmission Unit (MTU) for UE sessions.

        Defines the maximum packet size for user plane traffic.
        Common values are 1400 (for GTP overhead) or 1500 (standard Ethernet).
      '';
      example = 1500;
    };

    pCscf = lib.mkOption {
      type = lib.types.nullOr (lib.types.listOf lib.types.str);
      default = null;
      description = ''
        P-CSCF (Proxy Call Session Control Function) addresses.

        Used for IMS (IP Multimedia Subsystem) services.
        Leave null if IMS is not deployed.
      '';
      example = ["127.0.0.1" "::1"];
    };

    ctf = {
      enabled = lib.mkOption {
        type = lib.types.nullOr (lib.types.enum ["auto" "yes" "no"]);
        default = null;
        description = ''
          CTF (Charging Trigger Function) configuration.

          Controls whether charging information is collected:
          - `auto`: Automatically determine based on configuration (default)
          - `yes`: Force enable CTF
          - `no`: Disable CTF
        '';
        example = "auto";
      };
    };

    freeDiameter = lib.mkOption {
      type = lib.types.str;
      default = "@sysconfdir@/freeDiameter/smf.conf";
      description = ''
        Path to freeDiameter configuration file.

        freeDiameter is used for Diameter protocol communication,
        typically for charging and policy control.
      '';
      example = "@sysconfdir@/freeDiameter/smf.conf";
    };
  };

  config = lib.mkIf (open5gsCfg."5g".enable && open5gsCfg."5g".smf.enable) {
    smf = {
      generated = let
        yamlContent = {
          logger =
            {
              file = {
                inherit (cfg.logger.file) path;
              };
            }
            // lib.optionalAttrs (cfg.logger.level != null) {
              level = cfg.logger.level;
            };

          global = {
            max =
              {
                ue = cfg.global.max.ue;
              }
              // lib.optionalAttrs (cfg.global.max.peer != null) {
                peer = cfg.global.max.peer;
              };
          };

          smf =
            {
              sbi = {
                server = [
                  ({
                      address = cfg.sbi.server.address;
                    }
                    // lib.optionalAttrs (cfg.sbi.server.port != null) {
                      port = cfg.sbi.server.port;
                    })
                ];
                client =
                  lib.optionalAttrs (cfg.sbi.client.nrf.uri != null) {
                    nrf = [{uri = cfg.sbi.client.nrf.uri;}];
                  }
                  // {
                    scp = [{uri = cfg.sbi.client.scp.uri;}];
                  };
              };
              pfcp = {
                server = cfg.pfcp.server;
                client = {
                  upf = cfg.pfcp.client.upf;
                };
              };
              gtpc = {
                server = [{address = cfg.gtpc.server.address;}];
              };
              gtpu = {
                server = [{address = cfg.gtpu.server.address;}];
              };
              metrics = {
                server = [
                  {
                    address = cfg.metrics.server.address;
                    port = cfg.metrics.server.port;
                  }
                ];
              };
              session = cfg.session;
              dns = cfg.dns;
              mtu = cfg.mtu;
              freeDiameter = cfg.freeDiameter;
            }
            // lib.optionalAttrs (cfg.pCscf != null) {
              p-cscf = cfg.pCscf;
            }
            // lib.optionalAttrs (cfg.ctf.enabled != null) {
              ctf = {
                enabled = cfg.ctf.enabled;
              };
            };
        };
      in
        yamlFormat.generate "smf.yaml" yamlContent;
    };
  };
}
