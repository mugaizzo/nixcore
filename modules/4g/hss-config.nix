{
  lib,
  pkgs,
  config,
  ...
}: let
  cfg = config.hss;
  open5gsCfg = config.open5gs;
  yamlFormat = pkgs.formats.yaml {};
in {
  options.hss = {
    generated = lib.mkOption {
      type = lib.types.path;
      description = "Path to generated config.yaml";
    };

    db_uri = lib.mkOption {
      type = lib.types.str;
      default = "mongodb://localhost/open5gs";
      description = ''
        MongoDB connection URI for HSS database.
      '';
      example = "mongodb://localhost/open5gs";
    };

    logger = {
      file = {
        path = lib.mkOption {
          type = lib.types.str;
          default = "@localstatedir@/log/open5gs/hss.log";
          description = ''
            Path to the HSS log file.
          '';
          example = "/var/log/open5gs/hss.log";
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

    freeDiameter = lib.mkOption {
      type = lib.types.str;
      default = "open5gs-unstable/etc/freeDiameter/hss.conf";
      description = ''
        Path to freeDiameter configuration file for HSS.
        Path is relative to the nix store package root.
      '';
      example = "open5gs-unstable/etc/freeDiameter/hss.conf";
    };

    metrics = {
      server = lib.mkOption {
        type = lib.types.listOf (lib.types.submodule {
          options = {
            address = lib.mkOption {
              type = lib.types.str;
              description = "Metrics server address";
              example = "127.0.0.8";
            };

            port = lib.mkOption {
              type = lib.types.port;
              description = "Metrics server port";
              example = 9090;
            };
          };
        });
        default = [
          {
            address = "127.0.0.8";
            port = 9090;
          }
        ];
        description = ''
          Metrics server configuration.
        '';
      };
    };

    sms_over_ims = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = ''
        SMS over IMS configuration URI.
      '';
      example = "sip:smsc.mnc001.mcc001.3gppnetwork.org:7060;transport=tcp";
    };

    use_mongodb_change_stream = lib.mkOption {
      type = lib.types.nullOr lib.types.bool;
      default = null;
      description = ''
        Enable MongoDB change stream for real-time updates.
      '';
      example = true;
    };
  };

  config = lib.mkIf (open5gsCfg."4g".enable && open5gsCfg."4g".hss.enable) {
    hss = {
      generated = let
        yamlContent = {
          db_uri = cfg.db_uri;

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

          hss = {
            freeDiameter = cfg.freeDiameter;

            metrics = {
              server = cfg.metrics.server;
            };
          } // lib.optionalAttrs (cfg.sms_over_ims != null) {
            sms_over_ims = cfg.sms_over_ims;
          } // lib.optionalAttrs (cfg.use_mongodb_change_stream != null) {
            use_mongodb_change_stream = cfg.use_mongodb_change_stream;
          };
        };
      in
        yamlFormat.generate "hss.yaml" yamlContent;
    };
  };
}
