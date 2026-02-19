{
  lib,
  pkgs,
  config,
  ...
}: let
  cfg = config.nssf;
  open5gsCfg = config.open5gs;
  yamlFormat = pkgs.formats.yaml {};
  stripNixStore = path:
    if lib.hasPrefix "/nix/store/" path
    then builtins.replaceStrings ["/nix/store/"] [""] path
    else path;
in {
  options.nssf = {
    generated = lib.mkOption {
      type = lib.types.path;
      description = "Path to generated nssf.yaml";
    };

    logger = {
      file = {
        path = lib.mkOption {
          type = lib.types.str;
          default = "/var/log/open5gs/nssf.log";
          description = "Path to the NSSF log file.";
          example = "/var/log/open5gs/nssf.log";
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

    sbi = {
      server = lib.mkOption {
        type = lib.types.listOf (lib.types.submodule {
          options = {
            address = lib.mkOption {
              type = lib.types.str;
              description = "SBI server address";
              example = "127.0.0.14";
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
              example = "open5gs-nssf.svc.local";
            };
          };
        });
        default = [
          {
            address = "127.0.0.14";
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
                description = "NRF URI for SBI client";
                example = "http://127.0.0.10:7777";
              };
            };
          }));
          default = null;
          description = "SBI client NRF URIs.";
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
          default = [{uri = "http://127.0.0.200:7777";}];
          description = "SBI client SCP URIs.";
        };
        nsi = lib.mkOption {
          type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
            options = {
              uri = lib.mkOption {
                type = lib.types.str;
                description = "NSI URI for SBI client";
                example = "http://127.0.0.10:7777";
              };
              s_nssai = lib.mkOption {
                type = lib.types.submodule {
                  options = {
                    sst = lib.mkOption {
                      type = lib.types.int;
                      description = "Slice/Service Type";
                      example = 1;
                    };
                    sd = lib.mkOption {
                      type = lib.types.nullOr lib.types.str;
                      default = null;
                      description = "Slice Differentiator";
                      example = "000080";
                    };
                  };
                };
                description = "S-NSSAI";
              };
            };
          }));
          default = [
            {
              uri = "http://127.0.0.10:7777";

              s_nssai = {
                sst = 1;
                sd = null;
              };
            }
          ];
          description = "SBI client NSI URIs.";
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
                      description = "Directly communicate NRF management functions";
                      example = false;
                    };
                    disc = lib.mkOption {
                      type = lib.types.nullOr lib.types.bool;
                      default = null;
                      description = "Delegate discovery to SCP";
                      example = true;
                    };
                  };
                });
                default = null;
                description = "NRF delegation options";
              };
              scp = lib.mkOption {
                type = lib.types.nullOr (lib.types.submodule {
                  options = {
                    next = lib.mkOption {
                      type = lib.types.nullOr lib.types.bool;
                      default = null;
                      description = "Delegate to SCP for next-hop communications";
                      example = true;
                    };
                  };
                });
                default = null;
                description = "SCP delegation options";
              };
            };
          });
          default = null;
          description = "Delegation options for SBI client";
        };
      };
    };
  };

  config = lib.mkIf (open5gsCfg."5g".enable && open5gsCfg."5g".nssf.enable) {
    nssf = {
      generated = let
        filterNulls = lib.filterAttrs (n: v: v != null);
        yamlContent = {
          logger =
            {
              file = {
                path = stripNixStore cfg.logger.file.path;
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

          nssf = {
            sbi =
              {
                server = map filterNulls cfg.sbi.server;
              }
              // (let
                clientAttrs =
                  lib.optionalAttrs (cfg.sbi.client.nrf != null) {
                    nrf = cfg.sbi.client.nrf;
                  }
                  // lib.optionalAttrs (cfg.sbi.client.scp != null) {
                    scp = cfg.sbi.client.scp;
                  }
                  // lib.optionalAttrs (cfg.sbi.client.nsi != null) {
                    nsi =
                      map (
                        entry:
                          filterNulls {
                            uri = entry.uri;
                            s_nssai = filterNulls entry.s_nssai;
                          }
                      )
                      cfg.sbi.client.nsi;
                  }
                  // lib.optionalAttrs (cfg.sbi.client.delegated != null) {
                    delegated = cfg.sbi.client.delegated;
                  };
              in
                lib.optionalAttrs (clientAttrs != {}) {
                  client = clientAttrs;
                });
          };
        };
      in
        yamlFormat.generate "nssf.yaml" yamlContent;
    };
  };
}
