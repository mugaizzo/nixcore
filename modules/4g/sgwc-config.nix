{
  lib,
  pkgs,
  config,
  ...
}: let
  cfg = config.sgwc;
  open5gsCfg = config.open5gs;
  yamlFormat = pkgs.formats.yaml {};
in {
  options.sgwc = {
    generated = lib.mkOption {
      type = lib.types.path;
      description = "Path to generated sgwc.yaml";
    };

    logger = {
      file = {
        path = lib.mkOption {
          type = lib.types.str;
          default = "/var/log/open5gs/sgwc.log";
          description = ''
            Path to the SGW-C log file.
          '';
          example = "/var/log/open5gs/sgwc.log";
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

    gtpc = {
      server = lib.mkOption {
        type = lib.types.listOf (lib.types.submodule {
          options = {
            address = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "GTP-C server address";
              example = "127.0.0.3";
            };
            dev = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Network device for GTP-C server";
              example = "eth0";
            };
          };
        });
        default = [
          {address = "127.0.0.3";}
        ];
        description = ''
          GTP-C server configuration.
        '';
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
              example = "127.0.0.3";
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
              description = "Override PFCP address to be advertised to SGW-U";
              example = "open5gs-sgwc.svc.local";
            };
          };
        });
        default = [
          {address = "127.0.0.3";}
        ];
        description = ''
          PFCP server configuration.
        '';
      };

      client = {
        sgwu = lib.mkOption {
          type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
            options = {
              address = lib.mkOption {
                type = lib.types.str;
                description = "SGW-U address";
                example = "127.0.0.6";
              };
              tac = lib.mkOption {
                type = lib.types.nullOr (lib.types.either lib.types.ints.unsigned (lib.types.listOf lib.types.ints.unsigned));
                default = null;
                description = "Tracking Area Code(s) for SGW-U selection (decimal)";
                example = lib.literalExpression "[1, 3, 5, 8]";
              };
              apn = lib.mkOption {
                type = lib.types.nullOr (lib.types.either lib.types.str (lib.types.listOf lib.types.str));
                default = null;
                description = "APN(s) for SGW-U selection";
                example = lib.literalExpression ''["ims", "internet", "web"]'';
              };
              e_cell_id = lib.mkOption {
                type = lib.types.nullOr (lib.types.either lib.types.str (lib.types.listOf lib.types.str));
                default = null;
                description = "E-UTRAN Cell ID(s) for SGW-U selection (hex, 28bit)";
                example = lib.literalExpression ''["463", "123456789", "9413"]'';
              };
            };
          }));
          default = [{address = "127.0.0.6";}];
          description = ''
            SGW-U client configuration. SGW-C tries to associate with these SGW-U PFCP servers.
          '';
          example = lib.literalExpression ''[{ address = "127.0.0.6"; }]'';
        };
      };
    };
  };

  config = lib.mkIf (open5gsCfg."4g".enable && open5gsCfg."4g".sgwc.enable) {
    sgwc = {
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

          sgwc = {
            gtpc = {
              server = map filterNulls cfg.gtpc.server;
            };

            pfcp =
              {
                server = map filterNulls cfg.pfcp.server;
              }
              // lib.optionalAttrs (cfg.pfcp.client.sgwu != null) {
                client = {
                  sgwu = map filterNulls cfg.pfcp.client.sgwu;
                };
              };
          };
        };
      in
        yamlFormat.generate "sgwc.yaml" yamlContent;
    };
  };
}
