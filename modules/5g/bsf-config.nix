{
  lib,
  pkgs,
  config,
  ...
}: let
  cfg = config.bsf;
  open5gsCfg = config.open5gs;
  yamlFormat = pkgs.formats.yaml {};
in {
  options.bsf = {
    generated = lib.mkOption {
      type = lib.types.path;
      description = "Path to generated bsf.yaml";
    };

    logger = {
      file = {
        path = lib.mkOption {
          type = lib.types.str;
          default = "/var/log/open5gs/bsf.log";
          description = "Path to the BSF log file.";
          example = "/var/log/open5gs/bsf.log";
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

    bsf = {
      sbi = {
        server = lib.mkOption {
          type = lib.types.listOf (lib.types.submodule {
            options = {
              address = lib.mkOption {
                type = lib.types.str;
                description = "SBI server address";
                example = "127.0.0.15";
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
                example = "open5gs-bsf.svc.local";
              };
            };
          });
          default = [
            { address = "127.0.0.15"; port = 7777; }
          ];
          description = "SBI server configuration.";
        };

        client = {
          nrf = lib.mkOption {
            type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
              options = {
                uri = lib.mkOption {
                  type = lib.types.str;
                  description = "NRF URI for SBI client";
                  example = "http://127.0.0.10:7777";
                };
              };
            }));
            default = null;
            description = "NRF URIs for SBI client.";
            example = lib.literalExpression ''[{ uri = "http://127.0.0.10:7777"; }]'';
          };
          scp = lib.mkOption {
            type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
              options = {
                uri = lib.mkOption {
                  type = lib.types.str;
                  description = "SCP URI for SBI client";
                  example = "http://127.0.0.200:7777";
                };
              };
            }));
            default = [{ uri = "http://127.0.0.200:7777"; }];
            description = "SCP URIs for SBI client.";
            example = lib.literalExpression ''[{ uri = "http://127.0.0.200:7777"; }]'';
          };
          delegated = lib.mkOption {
            type = lib.types.nullOr (lib.types.submodule {
              options = {
                nrf = lib.mkOption {
                  type = lib.types.nullOr (lib.types.submodule {
                    options = {
                      nfm = lib.mkOption {
                        type = lib.types.nullOr lib.types.bool;
                        default = null;
                        description = "Delegate NRF management functions";
                        example = false;
                      };
                      disc = lib.mkOption {
                        type = lib.types.nullOr lib.types.bool;
                        default = null;
                        description = "Delegate NRF discovery";
                        example = false;
                      };
                    };
                  });
                  default = null;
                  description = "Delegation options for NRF";
                };
                scp = lib.mkOption {
                  type = lib.types.nullOr (lib.types.submodule {
                    options = {
                      next = lib.mkOption {
                        type = lib.types.nullOr lib.types.bool;
                        default = null;
                        description = "Delegate to SCP for next-hop communications";
                        example = false;
                      };
                    };
                  });
                  default = null;
                  description = "Delegation options for SCP";
                };
              };
            });
            default = null;
            description = "Delegation options for SBI client.";
          };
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
            description = "Path to server private key";
            example = "open5gs-unstable/etc/open5gs/tls/bsf.key";
          };
          cert = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Path to server certificate";
            example = "open5gs-unstable/etc/open5gs/tls/bsf.crt";
          };
          sslkeylogfile = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Path to SSL key log file for server";
            example = "open5gs-unstable/var/log/open5gs/tls/bsf-server-sslkeylog.log";
          };
          verify_client = lib.mkOption {
            type = lib.types.nullOr lib.types.bool;
            default = null;
            description = "Enable client certificate verification";
            example = true;
          };
          verify_client_cacert = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Path to CA certificate for client verification";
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
            description = "Path to CA certificate for client";
            example = "open5gs-unstable/etc/open5gs/tls/ca.crt";
          };
          client_sslkeylogfile = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Path to SSL key log file for client";
            example = "open5gs-unstable/var/log/open5gs/tls/bsf-client-sslkeylog.log";
          };
          client_private_key = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Path to client private key";
            example = "open5gs-unstable/etc/open5gs/tls/bsf.key";
          };
          client_cert = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Path to client certificate";
            example = "open5gs-unstable/etc/open5gs/tls/bsf.crt";
          };
        };
      };
    };
  };

  config = lib.mkIf (open5gsCfg."5g".enable && open5gsCfg."5g".bsf.enable) {
    bsf = {
      generated = let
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

          bsf = {
            sbi = {
              server = map filterNulls cfg.bsf.sbi.server;
            } // lib.optionalAttrs (cfg.bsf.sbi.client.nrf != null) {
              client.nrf = cfg.bsf.sbi.client.nrf;
            } // lib.optionalAttrs (cfg.bsf.sbi.client.scp != null) {
              client.scp = cfg.bsf.sbi.client.scp;
            } // lib.optionalAttrs (cfg.bsf.sbi.client.delegated != null) {
              client.delegated = cfg.bsf.sbi.client.delegated;
            };
          };

        } // lib.optionalAttrs (cfg.default.tls.server.scheme != null || cfg.default.tls.server.private_key != null || cfg.default.tls.server.cert != null || cfg.default.tls.server.sslkeylogfile != null || cfg.default.tls.server.verify_client != null || cfg.default.tls.server.verify_client_cacert != null || cfg.default.tls.client.scheme != null || cfg.default.tls.client.cacert != null || cfg.default.tls.client.client_sslkeylogfile != null || cfg.default.tls.client.client_private_key != null || cfg.default.tls.client.client_cert != null) {
          default = {
            tls = {
              server = filterNulls cfg.default.tls.server;
              client = filterNulls cfg.default.tls.client;
            };
          };
        };
      in
        yamlFormat.generate "bsf.yaml" yamlContent;
    };
  };
}
