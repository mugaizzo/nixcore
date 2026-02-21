{
  lib,
  pkgs,
  config,
  fltr,
  ...
}: let
  cfg = config.nrf;
  open5gsCfg = config.open5gs;
  commonDefaults = open5gsCfg.common;
  defaultMcc =
    if commonDefaults.plmn.mcc != null
    then commonDefaults.plmn.mcc
    else "999";
  defaultMnc =
    if commonDefaults.plmn.mnc != null
    then commonDefaults.plmn.mnc
    else "70";
  yamlFormat = pkgs.formats.yaml {};
in {
  options.nrf = {
    generated = lib.mkOption {
      type = lib.types.path;
      description = "Path to generated nrf.yaml";
    };

    logger = {
      file = {
        path = lib.mkOption {
          type = lib.types.str;
          default = "/var/log/open5gs/nrf.log";
          description = ''
            Path to the NRF log file.
          '';
          example = "/var/log/open5gs/nrf.log";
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

    serving = lib.mkOption {
      type = lib.types.listOf (lib.types.submodule {
        options = {
          plmn_id = lib.mkOption {
            type = lib.types.submodule {
              options = {
                mcc = lib.mkOption {
                  type = lib.types.str;
                  description = "Mobile Country Code";
                  example = "999";
                };
                mnc = lib.mkOption {
                  type = lib.types.str;
                  description = "Mobile Network Code";
                  example = "70";
                };
              };
            };
            description = "PLMN ID for NRF serving (5G roaming requires PLMN in NRF)";
          };
        };
      });
      default = [
        {
          plmn_id = {
            mcc = "999";
            mnc = "70";
          };
        }
      ];
      description = ''
        List of PLMN IDs for NRF serving. 5G roaming requires PLMN in NRF.
      '';
    };

    sbi = {
      server = lib.mkOption {
        type = lib.types.listOf (lib.types.submodule {
          options = {
            address = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "SBI server address";
              example = "127.0.0.10";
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
              example = "open5gs-nrf.svc.local";
            };
          };
        });
        default = [
          {
            address = "127.0.0.10";
            port = 7777;
          }
        ];
        description = ''
          SBI server configuration.

          Examples:
          - Bind to eth0 and advertise: `[{ dev = "eth0"; advertise = "open5gs-nrf.svc.local"; }]`
          - Custom port: `[{ address = "nrf.localdomain"; port = 7777; }]`
          - Bind and advertise: `[{ address = "127.0.0.10"; port = 7777; advertise = "open5gs-nrf.svc.local"; }]`
        '';
      };
    };

    default = {
      tls = {
        server = {
          scheme = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "TLS scheme for server";
            example = "https";
          };
          private_key = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Path to server private key (without /nix/store hash)";
            example = "open5gs-unstable/etc/open5gs/tls/nrf.key";
          };
          cert = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Path to server certificate (without /nix/store hash)";
            example = "open5gs-unstable/etc/open5gs/tls/nrf.crt";
          };
          sslkeylogfile = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = ''
              Path to SSL key log file for server.
              Allows capturing SSL/TLS session keys for debugging with Wireshark.
            '';
            example = "open5gs-unstable/var/log/open5gs/tls/nrf-server-sslkeylog.log";
          };
          verify_client = lib.mkOption {
            type = lib.types.nullOr lib.types.bool;
            default = null;
            description = "Enable client verification for TLS";
            example = true;
          };
          verify_client_cacert = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Path to CA certificate for client verification (without /nix/store hash)";
            example = "open5gs-unstable/etc/open5gs/tls/ca.crt";
          };
        };

        client = {
          scheme = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "TLS scheme for client";
            example = "https";
          };
          cacert = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Path to CA certificate for client (without /nix/store hash)";
            example = "open5gs-unstable/etc/open5gs/tls/ca.crt";
          };
          client_sslkeylogfile = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = ''
              Path to SSL key log file for client.
              Allows capturing SSL/TLS session keys for debugging with Wireshark.
            '';
            example = "open5gs-unstable/var/log/open5gs/tls/nrf-client-sslkeylog.log";
          };
          client_private_key = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Path to client private key (without /nix/store hash)";
            example = "open5gs-unstable/etc/open5gs/tls/nrf.key";
          };
          client_cert = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Path to client certificate (without /nix/store hash)";
            example = "open5gs-unstable/etc/open5gs/tls/nrf.crt";
          };
        };
      };
    };
  };

  config = lib.mkIf (open5gsCfg."5g".enable && open5gsCfg."5g".nrf.enable) {
    nrf = {
      generated = let
        yamlContent = fltr.filterNullsRecursive {
          logger = {
            file = {
              path = cfg.logger.file.path;
            };
            level = cfg.logger.level;
          };

          global = {
            max = {
              ue = cfg.global.max.ue;
              peer = cfg.global.max.peer;
            };
          };

          nrf = {
            serving = [
              {
                plmn_id = {
                  mcc = defaultMcc;
                  mnc = defaultMnc;
                };
              }
            ];
            sbi = {
              server = cfg.sbi.server;
            };
          };

          default = {
            tls = {
              server = cfg.default.tls.server;
              client = cfg.default.tls.client;
            };
          };
        };
      in
        yamlFormat.generate "nrf.yaml" yamlContent;
    };
  };
}
