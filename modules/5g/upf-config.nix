{
  lib,
  pkgs,
  config,
  ...
}: let
  cfg = config.upf;
  open5gsCfg = config.open5gs;
  yamlFormat = pkgs.formats.yaml {};
in {
  options.upf = {
    generated = lib.mkOption {
      type = lib.types.path;
      description = "Path to generated config.yaml";
    };

    logger = {
      file = {
        path = lib.mkOption {
          type = lib.types.str;
          default = "@localstatedir@/log/open5gs/upf.log";
          description = ''
            Path to the UPF log file.
          '';
          example = "/var/log/open5gs/upf.log";
        };
      };

      level = lib.mkOption {
        type = lib.types.nullOr (lib.types.enum ["fatal" "error" "warn" "info" "debug" "trace"]);
        default = null;
        description = ''
          Log level: fatal, error, warn, info (default), debug, or trace.
        '';
        example = "info";
      };
    };

    global = {
      max = {
        ue = lib.mkOption {
          type = lib.types.ints.positive;
          default = 1024;
          description = ''
            Maximum number of UE connections. Can be increased depending on memory size.
          '';
          example = 2048;
        };

        peer = lib.mkOption {
          type = lib.types.nullOr lib.types.ints.positive;
          default = null;
          description = ''
            Maximum number of peer connections.
          '';
          example = 64;
        };
      };
    };

    pfcp = {
      server = lib.mkOption {
        type = lib.types.listOf (lib.types.submodule {
          options = {
            address = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "PFCP server address";
              example = "127.0.0.7";
            };
            dev = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Network device for PFCP server";
              example = "eth0";
            };
            advertise = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Override PFCP address to be advertised to SMF";
              example = "open5gs-upf.svc.local";
            };
          };
        });
        default = [
          {address = "127.0.0.7";}
        ];
        description = ''
          PFCP server configuration.
        '';
      };

      client = {
        smf = lib.mkOption {
          type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
            options = {
              address = lib.mkOption {
                type = lib.types.str;
                description = "SMF address for UPF PFCP client to associate";
              };
            };
          }));
          default = null;
          description = ''
            UPF PFCP Client tries to associate with these SMF PFCP Servers.
          '';
          example = lib.literalExpression ''[{ address = "127.0.0.4"; }]'';
        };
      };
    };

    gtpu = {
      server = lib.mkOption {
        type = lib.types.listOf (lib.types.submodule {
          options = {
            address = lib.mkOption {
              type = lib.types.nullOr (lib.types.either lib.types.str (lib.types.listOf lib.types.str));
              default = null;
              description = "GTP-U server address(es)";
              example = lib.literalExpression ''["127.0.0.7" "::1"]'';
            };
            dev = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Network device for GTP-U server";
              example = "ens3";
            };
            advertise = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Override GTP-U address to be advertised inside S1AP messages";
              example = "upf1.5gc.mnc001.mcc001.3gppnetwork.org";
            };
            teid_range_indication = lib.mkOption {
              type = lib.types.nullOr lib.types.ints.unsigned;
              default = null;
              description = "TEID range indication for User Plane IP Resource information";
              example = 4;
            };
            teid_range = lib.mkOption {
              type = lib.types.nullOr lib.types.ints.unsigned;
              default = null;
              description = "TEID range value";
              example = 10;
            };
            network_instance = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Network instance identifier";
              example = "internet";
            };
            source_interface = lib.mkOption {
              type = lib.types.nullOr lib.types.ints.unsigned;
              default = null;
              description = "Source interface (0 = Access, 1 = Core)";
              example = 0;
            };
          };
        });
        default = [
          {address = "127.0.0.7";}
        ];
        description = ''
          GTP-U server configuration.
        '';
      };
    };

    session = lib.mkOption {
      type = lib.types.listOf (lib.types.submodule {
        options = {
          subnet = lib.mkOption {
            type = lib.types.str;
            description = "IP subnet for UE sessions (CIDR notation)";
            example = "10.45.0.0/16";
          };
          gateway = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Gateway IP address";
            example = "10.45.0.1";
          };
          dnn = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Data Network Name (DNN/APN)";
            example = "internet";
          };
          dev = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Network device/interface name";
            example = "ogstun2";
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

        Configure the corresponding network interfaces before use:
        ```bash
        sudo ip addr add 10.45.0.1/16 dev ogstun
        sudo ip addr add 2001:db8:cafe::1/48 dev ogstun2
        ```
      '';
    };

    metrics = {
      server = {
        address = lib.mkOption {
          type = lib.types.str;
          default = "127.0.0.7";
          description = "Metrics server address";
          example = "0.0.0.0";
        };

        port = lib.mkOption {
          type = lib.types.port;
          default = 9090;
          description = "Metrics server port";
          example = 9091;
        };
      };
    };
  };

  config = lib.mkIf (open5gsCfg."5g".enable && open5gsCfg."5g".upf.enable) {
    upf = {
      generated = let
        # Helper to clean up null values from attrsets
        filterNulls = lib.filterAttrs (n: v: v != null);

        yamlContent = {
          logger = {
            file = {
              path = cfg.logger.file.path;
            };
          } // lib.optionalAttrs (cfg.logger.level != null) {
            level = cfg.logger.level;
          };

          global = {
            max = {
              ue = cfg.global.max.ue;
            } // lib.optionalAttrs (cfg.global.max.peer != null) {
              peer = cfg.global.max.peer;
            };
          };

          upf = {
            pfcp = {
              server = map filterNulls cfg.pfcp.server;
            } // lib.optionalAttrs (cfg.pfcp.client.smf != null) {
              client.smf = cfg.pfcp.client.smf;
            };

            gtpu = {
              server = map filterNulls cfg.gtpu.server;
            };

            session = map filterNulls cfg.session;

            metrics = {
              server = [
                {
                  address = cfg.metrics.server.address;
                  port = cfg.metrics.server.port;
                }
              ];
            };
          };
        };
      in
        yamlFormat.generate "upf.yaml" yamlContent;
    };
  };
}
