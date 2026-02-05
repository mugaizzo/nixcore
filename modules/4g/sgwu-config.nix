{
  lib,
  pkgs,
  config,
  ...
}: let
  cfg = config.sgwu;
  open5gsCfg = config.open5gs;
  yamlFormat = pkgs.formats.yaml {};
in {
  options.sgwu = {
    generated = lib.mkOption {
      type = lib.types.path;
      description = "Path to generated sgwu.yaml";
    };

    logger = {
      file = {
        path = lib.mkOption {
          type = lib.types.str;
          default = "open5gs-unstable/var/log/open5gs/sgwu.log";
          description = ''
            Path to the SGW-U log file.
          '';
          example = "/var/log/open5gs/sgwu.log";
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
              example = "127.0.0.6";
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
              description = "Override PFCP address to be advertised to SGW-C";
              example = "open5gs-sgwu.svc.local";
            };
          };
        });
        default = [
          {address = "127.0.0.6";}
        ];
        description = ''
          PFCP server configuration.
        '';
      };

      client = {
        sgwc = lib.mkOption {
          type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
            options = {
              address = lib.mkOption {
                type = lib.types.str;
                description = "SGW-C address for SGW-U PFCP client to associate";
                example = "127.0.0.3";
              };
            };
          }));
          default = null;
          description = ''
            SGW-U PFCP Client tries to associate with these SGW-C PFCP Servers.
          '';
          example = lib.literalExpression ''[{ address = "127.0.0.3"; }]'';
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
              example = lib.literalExpression ''["127.0.0.6", "127.0.10.4"]'';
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
              description = "Override SGW-U GTP-U address to be advertised inside S1AP messages";
              example = "sgw1.epc.mnc001.mcc001.3gppnetwork.org";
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
          {address = "127.0.0.6";}
        ];
        description = ''
          GTP-U server configuration.
        '';
      };
    };
  };

  config = lib.mkIf (open5gsCfg."4g".enable && open5gsCfg."4g".sgwu.enable) {
    sgwu = {
      generated = let
        # Helper to clean up null values from attrsets
        filterNulls = lib.filterAttrs (n: v: v != null);

        yamlContent = {
          logger =
            {
              file = {
                path = cfg.logger.file.path;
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

          sgwu = {
            pfcp =
              {
                server = map filterNulls cfg.pfcp.server;
              }
              // lib.optionalAttrs (cfg.pfcp.client.sgwc != null) {
                client = {
                  sgwc = cfg.pfcp.client.sgwc;
                };
              };

            gtpu = {
              server = map filterNulls cfg.gtpu.server;
            };
          };
        };
      in
        yamlFormat.generate "sgwu.yaml" yamlContent;
    };
  };
}
