{
  lib,
  pkgs,
  config,
  ...
}: let
  cfg = config.sepp2;
  open5gsCfg = config.open5gs;
  yamlFormat = pkgs.formats.yaml {};
in {
  options.sepp2 = {
    generated = lib.mkOption {
      type = lib.types.path;
      description = "Path to generated sepp2.yaml";
    };

    logger = {
      file = {
        path = lib.mkOption {
          type = lib.types.str;
          default = "/var/log/open5gs/sepp2.log";
          description = ''
            Path to the SEPP2 log file.
          '';
          example = "/var/log/open5gs/sepp2.log";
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

    info = {
      port = {
        http = lib.mkOption {
          type = lib.types.nullOr lib.types.port;
          default = null;
          description = ''
            SEPP HTTP port number. Present if SEPP uses non-default HTTP port.
          '';
          example = 7777;
        };

        https = lib.mkOption {
          type = lib.types.nullOr lib.types.port;
          default = null;
          description = ''
            SEPP HTTPS port number. Present if SEPP uses non-default HTTPS port.
          '';
          example = 8888;
        };
      };
    };

    default = {
      tls = {
        server = {
          private_key = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = "@sysconfdir@/open5gs/tls/sepp2.key";
            description = "Path to server private key file";
            example = "open5gs-unstable/etc/open5gs/tls/sepp2.key";
          };

          cert = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = "@sysconfdir@/open5gs/tls/sepp2.crt";
            description = "Path to server certificate file";
            example = "open5gs-unstable/etc/open5gs/tls/sepp2.crt";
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

          sslkeylogfile = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Path to SSL key log file for Wireshark debugging";
            example = "open5gs-unstable/var/log/open5gs/tls/sepp2-server-sslkeylog.log";
          };
        };

        client = {
          cacert = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = "@sysconfdir@/open5gs/tls/ca.crt";
            description = "Path to CA certificate file";
            example = "open5gs-unstable/etc/open5gs/tls/ca.crt";
          };

          client_private_key = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Path to client private key file";
            example = "open5gs-unstable/etc/open5gs/tls/sepp2.key";
          };

          client_cert = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Path to client certificate file";
            example = "open5gs-unstable/etc/open5gs/tls/sepp2.crt";
          };

          client_sslkeylogfile = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Path to client SSL key log file for Wireshark debugging";
            example = "open5gs-unstable/var/log/open5gs/tls/sepp2-client-sslkeylog.log";
          };
        };
      };
    };

    sbi = {
      server = lib.mkOption {
        type = lib.types.listOf (lib.types.submodule {
          options = {
            address = lib.mkOption {
              type = lib.types.str;
              description = "SBI server address";
              example = "127.0.1.250";
            };
            port = lib.mkOption {
              type = lib.types.port;
              description = "SBI server port";
              example = 7777;
            };
          };
        });
        default = [
          {
            address = "127.0.1.250";
            port = 7777;
          }
        ];
        description = "SBI server configuration";
      };

      client = {
        nrf = lib.mkOption {
          type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
            options = {
              uri = lib.mkOption {
                type = lib.types.str;
                description = "NRF URI";
                example = "http://127.0.0.10:7777";
              };
            };
          }));
          default = null;
          description = "NRF client configuration";
        };

        scp = lib.mkOption {
          type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
            options = {
              uri = lib.mkOption {
                type = lib.types.str;
                description = "SCP URI";
                example = "http://127.0.0.200:7777";
              };
            };
          }));
          default = [
            {uri = "http://127.0.0.200:7777";}
          ];
          description = "SCP client configuration";
        };
      };
    };

    n32 = {
      server = lib.mkOption {
        type = lib.types.listOf (lib.types.submodule {
          options = {
            sender = lib.mkOption {
              type = lib.types.str;
              description = "Sender domain name";
              example = "sepp2.localdomain";
            };

            scheme = lib.mkOption {
              type = lib.types.nullOr (lib.types.enum ["http" "https"]);
              default = null;
              description = "URI scheme for N32 server";
              example = "https";
            };

            address = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "N32 server address";
              example = "127.0.1.251";
            };

            port = lib.mkOption {
              type = lib.types.nullOr lib.types.port;
              default = null;
              description = "N32 server port";
              example = 7777;
            };

            private_key = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Path to N32 server private key";
              example = "open5gs-unstable/etc/open5gs/tls/sepp2.key";
            };

            cert = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Path to N32 server certificate";
              example = "open5gs-unstable/etc/open5gs/tls/sepp2.crt";
            };

            verify_client = lib.mkOption {
              type = lib.types.nullOr lib.types.bool;
              default = null;
              description = "Enable N32 client certificate verification";
              example = true;
            };

            verify_client_cacert = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Path to CA certificate for N32 client verification";
              example = "open5gs-unstable/etc/open5gs/tls/ca.crt";
            };

            n32f = lib.mkOption {
              type = lib.types.nullOr (lib.types.submodule {
                options = {
                  scheme = lib.mkOption {
                    type = lib.types.nullOr (lib.types.enum ["http" "https"]);
                    default = null;
                    description = "URI scheme for N32 forwarding";
                    example = "https";
                  };

                  address = lib.mkOption {
                    type = lib.types.str;
                    description = "N32 forwarding address";
                    example = "127.0.1.252";
                  };

                  port = lib.mkOption {
                    type = lib.types.nullOr lib.types.port;
                    default = null;
                    description = "N32 forwarding port";
                    example = 7777;
                  };

                  private_key = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "Path to N32F private key";
                    example = "open5gs-unstable/etc/open5gs/tls/sepp2-n32f.key";
                  };

                  cert = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "Path to N32F certificate";
                    example = "open5gs-unstable/etc/open5gs/tls/sepp2-n32f.crt";
                  };

                  verify_client = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "Enable N32F client certificate verification";
                    example = true;
                  };

                  verify_client_cacert = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "Path to CA certificate for N32F client verification";
                    example = "open5gs-unstable/etc/open5gs/tls/ca.crt";
                  };
                };
              });
              default = null;
              description = "N32 forwarding configuration";
            };
          };
        });
        default = [
          {
            sender = "sepp2.localdomain";
            scheme = "https";
            address = "127.0.1.251";
            port = 7777;
            n32f = {
              scheme = "https";
              address = "127.0.1.252";
              port = 7777;
            };
          }
        ];
        description = "N32 server configuration";
      };
    };

    client = {
      sepp = lib.mkOption {
        type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
          options = {
            receiver = lib.mkOption {
              type = lib.types.str;
              description = "Receiver domain name";
              example = "sepp2.localdomain";
            };

            uri = lib.mkOption {
              type = lib.types.str;
              description = "SEPP URI";
              example = "https://sepp2.localdomain:7777";
            };

            resolve = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "IP address to resolve the URI to";
              example = "127.0.2.251";
            };

            cacert = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Path to CA certificate";
              example = "open5gs-unstable/etc/open5gs/tls/ca.crt";
            };

            client_private_key = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Path to client private key";
              example = "open5gs-unstable/etc/open5gs/tls/sepp2.key";
            };

            client_cert = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Path to client certificate";
              example = "open5gs-unstable/etc/open5gs/tls/sepp2.crt";
            };

            n32f = lib.mkOption {
              type = lib.types.nullOr (lib.types.submodule {
                options = {
                  uri = lib.mkOption {
                    type = lib.types.str;
                    description = "N32F URI";
                    example = "https://sepp2.localdomain:7777";
                  };

                  resolve = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "IP address to resolve the N32F URI to";
                    example = "127.0.2.252";
                  };

                  cacert = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "Path to CA certificate for N32F";
                    example = "open5gs-unstable/etc/open5gs/tls/ca.crt";
                  };

                  client_private_key = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "Path to N32F client private key";
                    example = "open5gs-unstable/etc/open5gs/tls/sepp2-n32f.key";
                  };

                  client_cert = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "Path to N32F client certificate";
                    example = "open5gs-unstable/etc/open5gs/tls/sepp2-n32f.crt";
                  };
                };
              });
              default = null;
              description = "N32 forwarding client configuration";
            };
          };
        }));
        default = [
          {
            receiver = "sepp2.localdomain";
            uri = "https://sepp2.localdomain:7777";
            resolve = "127.0.2.251";
            n32f = {
              uri = "https://sepp2.localdomain:7777";
              resolve = "127.0.2.252";
            };
          }
        ];
        description = "SEPP client configuration";
      };
    };
  };

  config = lib.mkIf (open5gsCfg."5g".enable && open5gsCfg."5g".sepp2.enable) {
    sepp2 = {
      generated = let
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

          sepp = filterNulls {
            info = lib.optionalAttrs (cfg.info.port.http != null || cfg.info.port.https != null) {
              port = filterNulls {
                http = cfg.info.port.http;
                https = cfg.info.port.https;
              };
            };

            default =
              lib.optionalAttrs (
                cfg.default.tls.server.private_key
                != null
                || cfg.default.tls.client.cacert != null
              ) {
                tls = filterNulls {
                  server = filterNulls {
                    private_key = cfg.default.tls.server.private_key;
                    cert = cfg.default.tls.server.cert;
                    verify_client = cfg.default.tls.server.verify_client;
                    verify_client_cacert = cfg.default.tls.server.verify_client_cacert;
                    sslkeylogfile = cfg.default.tls.server.sslkeylogfile;
                  };
                  client = filterNulls {
                    cacert = cfg.default.tls.client.cacert;
                    client_private_key = cfg.default.tls.client.client_private_key;
                    client_cert = cfg.default.tls.client.client_cert;
                    client_sslkeylogfile = cfg.default.tls.client.client_sslkeylogfile;
                  };
                };
              };

            sbi = {
              server = cfg.sbi.server;
              client = filterNulls {
                nrf = cfg.sbi.client.nrf;
                scp = cfg.sbi.client.scp;
              };
            };

            n32 =
              {
                server = map (srv:
                  filterNulls (srv
                    // lib.optionalAttrs (srv.n32f != null) {
                      n32f = filterNulls srv.n32f;
                    }))
                cfg.n32.server;
              }
              // lib.optionalAttrs (cfg.client.sepp != null) {
                client = {
                  sepp = map (sepp:
                    filterNulls (sepp
                      // lib.optionalAttrs (sepp.n32f != null) {
                        n32f = filterNulls sepp.n32f;
                      }))
                  cfg.client.sepp;
                };
              };
          };
        };
      in
        yamlFormat.generate "sepp2.yaml" yamlContent;
    };
  };
}
