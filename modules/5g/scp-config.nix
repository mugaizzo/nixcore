{
  lib,
  pkgs,
  config,
  ...
}: let
  cfg = config.scp;
  open5gsCfg = config.open5gs;
  yamlFormat = pkgs.formats.yaml {};
in {
  options.scp = {
    generated = lib.mkOption {
      type = lib.types.path;
      description = "Path to generated scp.yaml";
    };

    logger = {
      file = {
        path = lib.mkOption {
          type = lib.types.str;
          default = "/var/log/open5gs/scp.log";
          description = ''
            Path to the SCP log file.
          '';
          example = "/var/log/open5gs/scp.log";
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
            HTTP port number for SCP.
            If not present, defaults to TCP port 80 for "http" URIs.
          '';
          example = 7777;
        };

        https = lib.mkOption {
          type = lib.types.nullOr lib.types.port;
          default = null;
          description = ''
            HTTPS port number for SCP.
            If not present, defaults to TCP port 443 for "https" URIs.
          '';
          example = 8888;
        };
      };

      domain = lib.mkOption {
        type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
          options = {
            name = lib.mkOption {
              type = lib.types.str;
              description = "SCP Domain name";
              example = "SCP_Domain_1";
            };

            fqdn = lib.mkOption {
              type = lib.types.str;
              description = "Fully Qualified Domain Name for the SCP domain";
              example = "scp.localdomain";
            };

            port = {
              http = lib.mkOption {
                type = lib.types.nullOr lib.types.port;
                default = null;
                description = "HTTP port for this SCP domain (overrides global port)";
                example = 3333;
              };

              https = lib.mkOption {
                type = lib.types.nullOr lib.types.port;
                default = null;
                description = "HTTPS port for this SCP domain (overrides global port)";
                example = 4444;
              };
            };
          };
        }));
        default = null;
        description = ''
          SCP domain configuration with port numbers.
          Port configuration here takes precedence over global scpPorts.
        '';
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
              example = "127.0.0.200";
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
              description = "Override address (and optionally port) to be advertised";
              example = "open5gs-scp.svc.local:8888";
            };
          };
        });
        default = [
          {
            address = "127.0.0.200";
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
                description = "NRF URI for direct or indirect communication";
                example = "http://127.0.0.10:7777";
              };
            };
          }));
          default = [{uri = "http://127.0.0.10:7777";}];
          description = ''
            NRF client configuration for direct communication or indirect without delegation.
          '';
          example = lib.literalExpression ''[{ uri = "http://127.0.0.10:7777"; }]'';
        };

        scp = lib.mkOption {
          type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
            options = {
              uri = lib.mkOption {
                type = lib.types.str;
                description = "Next-hop SCP URI for indirect communication";
                example = "http://127.0.0.200:7777";
              };
            };
          }));
          default = null;
          description = ''
            SCP client configuration for delegating to next-hop SCP.
          '';
          example = lib.literalExpression ''[{ uri = "http://127.0.0.200:7777"; }]'';
        };

        delegated = {
          scp = {
            next = lib.mkOption {
              type = lib.types.nullOr lib.types.bool;
              default = null;
              description = ''
                Control delegation to SCP for next-hop communications.
                - null: AUTO delegation (all communications delegated to Next-SCP)
                - true: Delegate to SCP for next-hop
                - false: Do not delegate to SCP for next-hop
              '';
              example = true;
            };
          };
        };
      };
    };

    default = {
      tls = {
        server = {
          scheme = lib.mkOption {
            type = lib.types.nullOr (lib.types.enum ["http" "https"]);
            default = null;
            description = "Default server scheme (http or https)";
            example = "https";
          };

          private_key = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Path to server TLS private key";
            example = "open5gs-unstable/etc/open5gs/tls/scp.key";
          };

          cert = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Path to server TLS certificate";
            example = "open5gs-unstable/etc/open5gs/tls/scp.crt";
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
            description = "CA certificate for client verification";
            example = "open5gs-unstable/etc/open5gs/tls/ca.crt";
          };

          sslkeylogfile = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = ''
              Path to SSL key log file for Wireshark debugging.
              Captures SSL/TLS session keys for analysis.
            '';
            example = "open5gs-unstable/var/log/open5gs/tls/scp-server-sslkeylog.log";
          };
        };

        client = {
          scheme = lib.mkOption {
            type = lib.types.nullOr (lib.types.enum ["http" "https"]);
            default = null;
            description = "Default client scheme (http or https)";
            example = "https";
          };

          cacert = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Path to CA certificate for server verification";
            example = "open5gs-unstable/etc/open5gs/tls/ca.crt";
          };

          client_private_key = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Path to client TLS private key for mutual TLS";
            example = "open5gs-unstable/etc/open5gs/tls/scp.key";
          };

          client_cert = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Path to client TLS certificate for mutual TLS";
            example = "open5gs-unstable/etc/open5gs/tls/scp.crt";
          };

          client_sslkeylogfile = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = ''
              Path to SSL key log file for client connections debugging.
              Captures SSL/TLS session keys for analysis.
            '';
            example = "open5gs-unstable/var/log/open5gs/tls/scp-client-sslkeylog.log";
          };
        };
      };
    };
  };

  config = lib.mkIf (open5gsCfg."5g".enable && open5gsCfg."5g".scp.enable) {
    scp = {
      generated = let
        # Helper to clean up null values from attrsets
        filterNulls = lib.filterAttrs (n: v: v != null);

        # Build info section with port and domain
        infoSection = let
          portConfig = filterNulls {
            http = cfg.info.port.http;
            https = cfg.info.port.https;
          };
          domainConfig =
            if cfg.info.domain != null
            then
              map (d:
                filterNulls {
                  name = d.name;
                  fqdn = d.fqdn;
                  port = filterNulls {
                    http = d.port.http;
                    https = d.port.https;
                  };
                })
              cfg.info.domain
            else null;
        in
          filterNulls {
            port =
              if portConfig != {}
              then portConfig
              else null;
            domain = domainConfig;
          };

        # Build default TLS section
        defaultSection = let
          serverTls = filterNulls {
            scheme = cfg.default.tls.server.scheme;
            private_key = cfg.default.tls.server.private_key;
            cert = cfg.default.tls.server.cert;
            verify_client = cfg.default.tls.server.verify_client;
            verify_client_cacert = cfg.default.tls.server.verify_client_cacert;
            sslkeylogfile = cfg.default.tls.server.sslkeylogfile;
          };
          clientTls = filterNulls {
            scheme = cfg.default.tls.client.scheme;
            cacert = cfg.default.tls.client.cacert;
            client_private_key = cfg.default.tls.client.client_private_key;
            client_cert = cfg.default.tls.client.client_cert;
            client_sslkeylogfile = cfg.default.tls.client.client_sslkeylogfile;
          };
          tlsConfig = filterNulls {
            server =
              if serverTls != {}
              then serverTls
              else null;
            client =
              if clientTls != {}
              then clientTls
              else null;
          };
        in
          if tlsConfig != {}
          then {tls = tlsConfig;}
          else {};

        # Build SBI client section
        sbiClient = let
          delegatedConfig =
            if cfg.sbi.client.delegated.scp.next != null
            then {
              scp.next =
                if cfg.sbi.client.delegated.scp.next
                then "yes"
                else "no";
            }
            else {};
        in
          filterNulls {
            nrf = cfg.sbi.client.nrf;
            scp = cfg.sbi.client.scp;
          }
          // (
            if delegatedConfig != {}
            then {delegated = delegatedConfig;}
            else {}
          );

        yamlContent =
          {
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

            scp =
              filterNulls {
                sbi =
                  {
                    server = map filterNulls cfg.sbi.server;
                  }
                  // (
                    if sbiClient != {}
                    then {client = sbiClient;}
                    else {}
                  );
              }
              // (
                if infoSection != {}
                then {info = infoSection;}
                else {}
              );
          }
          // defaultSection;
      in
        yamlFormat.generate "scp.yaml" yamlContent;
    };
  };
}
