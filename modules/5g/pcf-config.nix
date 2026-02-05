{
  lib,
  pkgs,
  config,
  ...
}: let
  cfg = config.pcf;
  open5gsCfg = config.open5gs;
  yamlFormat = pkgs.formats.yaml {};
in {
  options.pcf = {
    generated = lib.mkOption {
      type = lib.types.path;
      description = "Path to generated config.yaml";
    };

    db_uri = lib.mkOption {
      type = lib.types.str;
      default = "mongodb://localhost/open5gs";
      description = "MongoDB URI for PCF database";
      example = "mongodb://localhost/open5gs";
    };

    logger = {
      file = {
        path = lib.mkOption {
          type = lib.types.str;
          default = "@localstatedir@/log/open5gs/pcf.log";
          description = "Path to the PCF log file.";
          example = "/var/log/open5gs/pcf.log";
        };
      };
      level = lib.mkOption {
        type = lib.types.nullOr (lib.types.enum ["fatal" "error" "warn" "info" "debug" "trace"]);
        default = null;
        description = "Log level: fatal, error, warn, info (default), debug, or trace.";
        example = "info";
      };
    };

    global = {
      max = {
        ue = lib.mkOption {
          type = lib.types.ints.positive;
          default = 1024;
          description = "Maximum number of UE connections.";
          example = 2048;
        };
        peer = lib.mkOption {
          type = lib.types.nullOr lib.types.ints.positive;
          default = null;
          description = "Maximum number of peer connections.";
          example = 64;
        };
      };
    };

    pcf = {
      sbi = {
        server = lib.mkOption {
          type = lib.types.listOf (lib.types.submodule {
            options = {
              address = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
                description = "SBI server address";
                example = "127.0.0.13";
              };
              port = lib.mkOption {
                type = lib.types.nullOr lib.types.port;
                default = null;
                description = "SBI server port";
                example = 7777;
              };
              dev = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
                description = "Network device for SBI server";
                example = "eth0";
              };
              advertise = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
                description = "Advertise address for SBI server";
                example = "open5gs-pcf.svc.local";
              };
            };
          });
          default = [
            { address = "127.0.0.13"; port = 7777; }
          ];
          description = "SBI server configuration.";
        };

        client = {
          nrf = lib.mkOption {
            type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
              options = {
                uri = lib.mkOption {
                  type = lib.types.str;
                  description = "NRF URI for PCF SBI client";
                  example = "http://127.0.0.10:7777";
                };
              };
            }));
            default = null;
            description = "PCF SBI client NRF URIs.";
            example = lib.literalExpression ''[{ uri = "http://127.0.0.10:7777"; }]'';
          };
          scp = lib.mkOption {
            type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
              options = {
                uri = lib.mkOption {
                  type = lib.types.str;
                  description = "SCP URI for PCF SBI client";
                  example = "http://127.0.0.200:7777";
                };
              };
            }));
            default = null;
            description = "PCF SBI client SCP URIs.";
            example = lib.literalExpression ''[{ uri = "http://127.0.0.200:7777"; }]'';
          };
          delegated = lib.mkOption {
            type = lib.types.nullOr (lib.types.submodule {
              options = {
                nrf = lib.mkOption {
                  type = lib.types.submodule {
                    options = {
                      nfm = lib.mkOption {
                        type = lib.types.nullOr (lib.types.enum ["yes" "no"]);
                        default = null;
                        description = "Delegate NRF management functions";
                        example = "no";
                      };
                      disc = lib.mkOption {
                        type = lib.types.nullOr (lib.types.enum ["yes" "no"]);
                        default = null;
                        description = "Delegate NRF discovery";
                        example = "yes";
                      };
                    };
                  };
                  default = {};
                  description = "NRF delegation options";
                };
                scp = lib.mkOption {
                  type = lib.types.submodule {
                    options = {
                      next = lib.mkOption {
                        type = lib.types.nullOr (lib.types.enum ["yes" "no"]);
                        default = null;
                        description = "Delegate to SCP for next-hop";
                        example = "yes";
                      };
                    };
                  };
                  default = {};
                  description = "SCP delegation options";
                };
              };
            });
            default = null;
            description = "Delegation configuration for SBI client.";
          };
        };
      };

      metrics = {
        server = lib.mkOption {
          type = lib.types.listOf (lib.types.submodule {
            options = {
              address = lib.mkOption {
                type = lib.types.str;
                default = "127.0.0.13";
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
          });
          default = [
            { address = "127.0.0.13"; port = 9090; }
          ];
          description = "Metrics server configuration.";
        };
      };
    };

    default = {
      tls = {
        server = {
          scheme = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "TLS server scheme";
            example = "https";
          };
          private_key = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "TLS server private key path";
            example = "open5gs-unstable/etc/open5gs/tls/pcf.key";
          };
          cert = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "TLS server certificate path";
            example = "open5gs-unstable/etc/open5gs/tls/pcf.crt";
          };
          sslkeylogfile = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "TLS server SSL key log file path";
            example = "open5gs-unstable/var/log/open5gs/tls/pcf-server-sslkeylog.log";
          };
          verify_client = lib.mkOption {
            type = lib.types.nullOr lib.types.bool;
            default = null;
            description = "Enable TLS client verification";
            example = true;
          };
          verify_client_cacert = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "TLS client CA certificate path";
            example = "open5gs-unstable/etc/open5gs/tls/ca.crt";
          };
        };
        client = {
          scheme = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "TLS client scheme";
            example = "https";
          };
          cacert = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "TLS client CA certificate path";
            example = "open5gs-unstable/etc/open5gs/tls/ca.crt";
          };
          client_sslkeylogfile = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "TLS client SSL key log file path";
            example = "open5gs-unstable/var/log/open5gs/tls/pcf-client-sslkeylog.log";
          };
          client_private_key = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "TLS client private key path";
            example = "open5gs-unstable/etc/open5gs/tls/pcf.key";
          };
          client_cert = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "TLS client certificate path";
            example = "open5gs-unstable/etc/open5gs/tls/pcf.crt";
          };
        };
      };
    };
  };

  config = lib.mkIf (open5gsCfg."5g".enable && open5gsCfg."5g".pcf.enable) {
    pcf = {
      generated = let
        filterNulls = lib.filterAttrs (n: v: v != null);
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
          pcf = {
            sbi = {
              server = map filterNulls cfg.pcf.sbi.server;
            } // lib.optionalAttrs (cfg.pcf.sbi.client.nrf != null) {
              client.nrf = cfg.pcf.sbi.client.nrf;
            } // lib.optionalAttrs (cfg.pcf.sbi.client.scp != null) {
              client.scp = cfg.pcf.sbi.client.scp;
            } // lib.optionalAttrs (cfg.pcf.sbi.client.delegated != null) {
              client.delegated = cfg.pcf.sbi.client.delegated;
            };
            metrics = {
              server = map filterNulls cfg.pcf.metrics.server;
            };
          };
          default = {
            tls = {
              server = filterNulls cfg.default.tls.server;
              client = filterNulls cfg.default.tls.client;
            };
          };
        };
      in
        yamlFormat.generate "pcf.yaml" yamlContent;
    };
  };
}
