{
  lib,
  pkgs,
  config,
  ...
}: let
  cfg = config.udm;
  open5gsCfg = config.open5gs;
  yamlFormat = pkgs.formats.yaml {};
in {
  options.udm = {
    generated = lib.mkOption {
      type = lib.types.path;
      description = "Path to generated config.yaml";
    };

    logger = {
      file = {
        path = lib.mkOption {
          type = lib.types.str;
          default = "/var/log/open5gs/udm.log";
          description = "Path to the UDM log file.";
          example = "/var/log/open5gs/udm.log";
        };
      };

      level = lib.mkOption {
        type = lib.types.nullOr (lib.types.enum ["fatal" "error" "warn" "info" "debug" "trace"]);
        default = null;
        description = "Log level for the UDM.";
        example = "info";
      };
    };

    global = {
      max = {
        ue = lib.mkOption {
          type = lib.types.ints.positive;
          default = 1024;
          description = "Maximum number of User Equipment (UE) connections.";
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

    hnet = lib.mkOption {
      type = lib.types.listOf (lib.types.submodule {
        options = {
          id = lib.mkOption {
            type = lib.types.ints.positive;
            description = "Home network public key identifier (PKI) value.";
            example = 1;
          };
          scheme = lib.mkOption {
            type = lib.types.ints.positive;
            description = "Protection scheme identifier.";
            example = 1;
          };
          key = lib.mkOption {
            type = lib.types.str;
            description = "Path to the private key file.";
            example = "open5gs-unstable/etc/open5gs/hnet/curve25519-1.key";
          };
        };
      });
      default = [
        {
          id = 1;
          scheme = 1;
          key = "open5gs-unstable/etc/open5gs/hnet/curve25519-1.key";
        }
        {
          id = 2;
          scheme = 2;
          key = "open5gs-unstable/etc/open5gs/hnet/secp256r1-2.key";
        }
        {
          id = 3;
          scheme = 1;
          key = "open5gs-unstable/etc/open5gs/hnet/curve25519-3.key";
        }
        {
          id = 4;
          scheme = 2;
          key = "open5gs-unstable/etc/open5gs/hnet/secp256r1-4.key";
        }
        {
          id = 5;
          scheme = 1;
          key = "open5gs-unstable/etc/open5gs/hnet/curve25519-5.key";
        }
        {
          id = 6;
          scheme = 2;
          key = "open5gs-unstable/etc/open5gs/hnet/secp256r1-6.key";
        }
      ];
      description = "Home Network Public Key configuration.";
    };

    sbi = {
      server = lib.mkOption {
        type = lib.types.listOf (lib.types.submodule {
          options = {
            address = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "SBI server address";
              example = "127.0.0.12";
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
              example = "open5gs-udm.svc.local";
            };
          };
        });
        default = [
          {
            address = "127.0.0.12";
            port = 7777;
          }
        ];
        description = "SBI server configuration.";
      };

      client = {
        nrf = lib.mkOption {
          type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
            options = {
              uri = lib.mkOption {
                type = lib.types.str;
                description = "NRF URI for direct communication";
                example = "http://127.0.0.10:7777";
              };
            };
          }));
          default = null;
          description = "NRF (Network Repository Function) URIs for direct communication.";
        };

        scp = lib.mkOption {
          type = lib.types.listOf (lib.types.submodule {
            options = {
              uri = lib.mkOption {
                type = lib.types.str;
                description = "SCP URI for indirect communication";
                example = "http://127.0.0.200:7777";
              };
            };
          });
          default = [
            {uri = "http://127.0.0.200:7777";}
          ];
          description = "SCP (Service Communication Proxy) URIs for indirect communication.";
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
          description = "Delegation configuration for NRF and SCP communication.";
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
                    example = "open5gs-unstable/etc/open5gs/tls/udm.key";
                  };
                  cert = lib.mkOption {
                    type = lib.types.str;
                    description = "Path to server certificate";
                    example = "open5gs-unstable/etc/open5gs/tls/udm.crt";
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
                    example = "open5gs-unstable/etc/open5gs/tls/ca.crt";
                  };
                  sslkeylogfile = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "SSL key log file for Wireshark debugging";
                    example = "open5gs-unstable/var/log/open5gs/tls/udm-server-sslkeylog.log";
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
                    example = "open5gs-unstable/etc/open5gs/tls/ca.crt";
                  };
                  client_private_key = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "Path to client private key";
                    example = "open5gs-unstable/etc/open5gs/tls/udm.key";
                  };
                  client_cert = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "Path to client certificate";
                    example = "open5gs-unstable/etc/open5gs/tls/udm.crt";
                  };
                  sslkeylogfile = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "SSL key log file for Wireshark debugging";
                    example = "open5gs-unstable/var/log/open5gs/tls/udm-client-sslkeylog.log";
                  };
                };
              });
              default = null;
              description = "Client TLS configuration";
            };
          };
        });
        default = null;
        description = "Default TLS configuration for both server and client.";
      };
    };
  };

  config = lib.mkIf (open5gsCfg."5g".enable && open5gsCfg."5g".udm.enable) {
    udm = {
      generated =
        let
          filterNulls = lib.filterAttrs (n: v: v != null);
          yamlContent = filterNulls {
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

            udm = {
              hnet = cfg.hnet;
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
          yamlFormat.generate "udm.yaml" yamlContent;
    };
  };
}
