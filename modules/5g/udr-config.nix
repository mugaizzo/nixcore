{
  lib,
  pkgs,
  config,
  ...
}: let
  cfg = config.udr;
  open5gsCfg = config.open5gs;
  yamlFormat = pkgs.formats.yaml {};
in {
  options.udr = {
    generated = lib.mkOption {
      type = lib.types.path;
      description = "Path to generated config.yaml";
    };
    db_uri = lib.mkOption {
      type = lib.types.str;
      default = "mongodb://localhost/open5gs";
      description = ''
        MongoDB database URI for UDR.

        Connection string for the MongoDB database where UDR stores subscriber data.
      '';
      example = "mongodb://mongo.example.com:27017/open5gs";
    };

    logger = {
      file = {
        path = lib.mkOption {
          type = lib.types.str;
          default = "@localstatedir@/log/open5gs/udr.log";
          description = ''
            Path to the UDR log file.
          '';
          example = "/var/log/open5gs/udr.log";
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

    sbi = {
      server = lib.mkOption {
        type = lib.types.listOf (lib.types.submodule {
          options = {
            address = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "SBI server address";
              example = "127.0.0.20";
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
              description = "Network device to bind to";
              example = "eth0";
            };
            advertise = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Advertised address (can include port)";
              example = "open5gs-udr.svc.local";
            };
          };
        });
        default = [
          {
            address = "127.0.0.20";
            port = 7777;
          }
        ];
        description = ''
          SBI server configuration.
        '';
      };

      client = {
        nrf = lib.mkOption {
          type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
            options = {
              uri = lib.mkOption {
                type = lib.types.str;
                description = "NRF URI for direct communication";
              };
            };
          }));
          default = null;
          description = ''
            NRF (Network Repository Function) URIs for direct communication.
          '';
          example = lib.literalExpression ''[{ uri = "http://127.0.0.10:7777"; }]'';
        };

        scp = lib.mkOption {
          type = lib.types.listOf (lib.types.submodule {
            options = {
              uri = lib.mkOption {
                type = lib.types.str;
                description = "SCP URI for indirect communication";
              };
            };
          });
          default = [
            {uri = "http://127.0.0.200:7777";}
          ];
          description = ''
            SCP (Service Communication Proxy) URIs for indirect communication.
          '';
        };

        delegated = lib.mkOption {
          type = lib.types.nullOr (lib.types.submodule {
            options = {
              nrf = lib.mkOption {
                type = lib.types.nullOr (lib.types.submodule {
                  options = {
                    nfm = lib.mkOption {
                      type = lib.types.nullOr (lib.types.enum ["yes" "no"]);
                      default = null;
                      description = "Delegate NRF management functions (yes/no)";
                      example = "no";
                    };
                    disc = lib.mkOption {
                      type = lib.types.nullOr (lib.types.enum ["yes" "no"]);
                      default = null;
                      description = "Delegate NRF discovery (yes/no)";
                      example = "yes";
                    };
                  };
                });
                default = null;
                description = "NRF delegation configuration";
              };

              scp = lib.mkOption {
                type = lib.types.nullOr (lib.types.submodule {
                  options = {
                    next = lib.mkOption {
                      type = lib.types.nullOr (lib.types.enum ["yes" "no"]);
                      default = null;
                      description = "Delegate to SCP for next-hop (yes/no)";
                      example = "yes";
                    };
                  };
                });
                default = null;
                description = "SCP delegation configuration";
              };
            };
          });
          default = null;
          description = ''
            Delegation configuration for NRF and SCP communication.

            - If not set: AUTO delegation (all communications delegated to SCP)
            - Set explicitly to control which functions are delegated
          '';
          example = lib.literalExpression ''
            {
              nrf = {
                nfm = "no";   # Directly communicate NRF management
                disc = "yes"; # Delegate discovery to SCP
              };
              scp = {
                next = "yes"; # Delegate next-hop to SCP
              };
            }
          '';
        };
      };
    };

    default = {
      tls = lib.mkOption {
        type = lib.types.nullOr (lib.types.submodule {
          options = {
            server = lib.mkOption {
              type = lib.types.nullOr (lib.types.submodule {
                options = {
                  scheme = lib.mkOption {
                    type = lib.types.enum ["http" "https"];
                    default = "https";
                    description = "Server scheme (http/https)";
                  };
                  private_key = lib.mkOption {
                    type = lib.types.str;
                    description = "Path to server private key";
                    example = "@sysconfdir@/open5gs/tls/udr.key";
                  };
                  cert = lib.mkOption {
                    type = lib.types.str;
                    description = "Path to server certificate";
                    example = "@sysconfdir@/open5gs/tls/udr.crt";
                  };
                  verify_client = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "Enable client certificate verification";
                  };
                  verify_client_cacert = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "CA certificate for client verification";
                    example = "@sysconfdir@/open5gs/tls/ca.crt";
                  };
                  sslkeylogfile = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "SSL key log file for Wireshark debugging";
                    example = "@localstatedir@/log/open5gs/tls/udr-server-sslkeylog.log";
                  };
                };
              });
              default = null;
              description = "Server TLS configuration";
            };

            client = lib.mkOption {
              type = lib.types.nullOr (lib.types.submodule {
                options = {
                  scheme = lib.mkOption {
                    type = lib.types.enum ["http" "https"];
                    default = "https";
                    description = "Client scheme (http/https)";
                  };
                  cacert = lib.mkOption {
                    type = lib.types.str;
                    description = "Path to CA certificate";
                    example = "@sysconfdir@/open5gs/tls/ca.crt";
                  };
                  client_private_key = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "Path to client private key";
                    example = "@sysconfdir@/open5gs/tls/udr.key";
                  };
                  client_cert = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "Path to client certificate";
                    example = "@sysconfdir@/open5gs/tls/udr.crt";
                  };
                  sslkeylogfile = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "SSL key log file for Wireshark debugging";
                    example = "@localstatedir@/log/open5gs/tls/udr-client-sslkeylog.log";
                  };
                };
              });
              default = null;
              description = "Client TLS configuration";
            };
          };
        });
        default = null;
        description = ''
          Default TLS configuration for both server and client.

          Enables HTTPS scheme with TLS encryption for secure communication.
        '';
      };
    };
  };

  config = lib.mkIf (open5gsCfg."4g".enable && open5gsCfg."4g".udr.enable) {
    udr = {
      generated = 
        let
          # Helper to clean up null values from attrsets
          filterNulls = lib.filterAttrs (n: v: v != null);

          yamlContent = filterNulls {
            db_uri = cfg.db_uri;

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

            udr = {
              sbi = {
                server = map filterNulls cfg.sbi.server;
                client =
                  filterNulls {
                    nrf = cfg.sbi.client.nrf;
                    scp = cfg.sbi.client.scp;
                  }
                  // lib.optionalAttrs (cfg.sbi.client.delegated != null) {
                    delegated = let
                      delegated = cfg.sbi.client.delegated;
                    in
                      filterNulls {
                        nrf =
                          if delegated.nrf != null
                          then filterNulls delegated.nrf
                          else null;
                        scp =
                          if delegated.scp != null
                          then filterNulls delegated.scp
                          else null;
                      };
                  };
              };
            };

            default =
              if cfg.default.tls != null
              then {
                tls = filterNulls {
                  server =
                    if cfg.default.tls.server != null
                    then filterNulls cfg.default.tls.server
                    else null;
                  client =
                    if cfg.default.tls.client != null
                    then filterNulls cfg.default.tls.client
                    else null;
                };
              }
              else null;
          };
        in
          yamlFormat.generate "udr.yaml" yamlContent;
    };
  };
}
