{
  lib,
  pkgs,
  config,
  fltr,
  ...
}: let
  cfg = config.amf;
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
  defaultLogger =
    if commonDefaults.logger.level != null
    then commonDefaults.logger.level
    else null;
  yamlFormat = pkgs.formats.yaml {};
  stripNixStore = path:
    if lib.hasPrefix "/nix/store/" path
    then builtins.replaceStrings ["/nix/store/"] [""] path
    else path;
in {
  options.amf = {
    generated = lib.mkOption {
      type = lib.types.path;
      description = "Path to generated amf.yaml";
    };

    logger = {
      file = {
        path = lib.mkOption {
          type = lib.types.str;
          default = "/var/log/open5gs/amf.log";
          description = "Path to the AMF log file.";
          example = "/var/log/open5gs/amf.log";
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
              example = "127.0.0.5";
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
              example = "open5gs-amf.svc.local";
            };
          };
        });
        default = [
          {
            address = "127.0.0.5";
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
          default = [
            {
              uri = "http://127.0.0.200:7777";
            }
          ];
          description = "SBI client SCP URIs.";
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

    ngap = {
      server = lib.mkOption {
        type = lib.types.listOf (lib.types.submodule {
          options = {
            address = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "NGAP server address";
              example = "127.0.0.5";
            };
            dev = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Network device for NGAP server";
              example = "eth0";
            };
          };
        });
        default = [{address = "127.0.0.5";}];
        description = "NGAP server configuration.";
      };
    };

    metrics = {
      server = lib.mkOption {
        type = lib.types.listOf (lib.types.submodule {
          options = {
            address = lib.mkOption {
              type = lib.types.str;
              description = "Metrics server address";
              example = "127.0.0.5";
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
            address = "127.0.0.5";
            port = 9090;
          }
        ];
        description = "Metrics server configuration.";
      };
    };

    guami = lib.mkOption {
      type = lib.types.listOf (lib.types.submodule {
        options = {
          plmn_id = lib.mkOption {
            type = lib.types.submodule {
              options = {
                mcc = lib.mkOption {
                  type = lib.types.nullOr lib.types.str;
                  description = "Mobile Country Code";
                  example = "999";
                };
                mnc = lib.mkOption {
                  type = lib.types.nullOr lib.types.str;
                  description = "Mobile Network Code";
                  example = "70";
                };
              };
            };
            description = "PLMN ID";
          };
          amf_id = lib.mkOption {
            type = lib.types.submodule {
              options = {
                region = lib.mkOption {
                  type = lib.types.int;
                  description = "AMF region";
                  example = 2;
                };
                set = lib.mkOption {
                  type = lib.types.int;
                  description = "AMF set";
                  example = 1;
                };
              };
            };
            description = "AMF ID";
          };
        };
      });
      default = [
        {
          plmn_id = {
            mcc = "999";
            mnc = "70";
          };
          amf_id = {
            region = 2;
            set = 1;
          };
        }
      ];
      description = "GUAMI configuration.";
    };

    tai = lib.mkOption {
      type = lib.types.listOf (lib.types.submodule {
        options = {
          plmn_id = lib.mkOption {
            type = lib.types.submodule {
              options = {
                mcc = lib.mkOption {
                  type = lib.types.nullOr lib.types.str;
                  description = "Mobile Country Code";
                  example = "999";
                };
                mnc = lib.mkOption {
                  type = lib.types.nullOr lib.types.str;
                  description = "Mobile Network Code";
                  example = "70";
                };
              };
            };
            description = "PLMN ID";
          };
          tac = lib.mkOption {
            type = lib.types.either lib.types.int (lib.types.listOf lib.types.int);
            description = "Tracking Area Code";
            example = 1;
          };
        };
      });
      default = [
        {
          plmn_id = {
            mcc = "999";
            mnc = "70";
          };
          tac = 1;
        }
      ];
      description = "TAI configuration.";
    };

    access_control = lib.mkOption {
      type = lib.types.listOf (lib.types.submodule {
        options = {
          plmn_id = lib.mkOption {
            type = lib.types.nullOr (lib.types.submodule {
              options = {
                mcc = lib.mkOption {
                  type = lib.types.nullOr lib.types.str;
                  default = null;
                  description = "Mobile Country Code";
                  example = "999";
                };
                mnc = lib.mkOption {
                  type = lib.types.nullOr lib.types.str;
                  default = null;
                  description = "Mobile Network Code";
                  example = "70";
                };
              };
            });
            default = null;
            description = "PLMN ID entry";
          };
          default_reject_cause = lib.mkOption {
            type = lib.types.nullOr lib.types.int;
            default = null;
            description = "Default Reject cause";
            example = 13;
          };
        };
      });
      default = [];
      description = "Access control configuration";
    };

    plmn_support = lib.mkOption {
      type = lib.types.listOf (lib.types.submodule {
        options = {
          plmn_id = lib.mkOption {
            type = lib.types.submodule {
              options = {
                mcc = lib.mkOption {
                  type = lib.types.nullOr lib.types.str;
                  description = "Mobile Country Code";
                  example = "999";
                };
                mnc = lib.mkOption {
                  type = lib.types.nullOr lib.types.str;
                  description = "Mobile Network Code";
                  example = "70";
                };
              };
            };
            description = "PLMN ID";
          };
          s_nssai = lib.mkOption {
            type = lib.types.listOf (lib.types.submodule {
              options = {
                sst = lib.mkOption {
                  type = lib.types.int;
                  description = "Slice/Service Type";
                  example = 1;
                };
                sd = lib.mkOption {
                  type = lib.types.nullOr lib.types.int;
                  default = null;
                  description = "Slice Differentiator";
                  example = 010000;
                };
              };
            });
            description = "Supported S-NSSAI list";
          };
        };
      });
      default = [
        {
          plmn_id = {
            mcc = "999";
            mnc = "70";
          };
          s_nssai = [{sst = 1;}];
        }
      ];
      description = "PLMN support configuration.";
    };

    security = {
      integrity_order = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = ["NIA2" "NIA1" "NIA0"];
        description = "Integrity algorithm order";
        example = ["NIA2" "NIA1" "NIA0"];
      };
      ciphering_order = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = ["NEA0" "NEA1" "NEA2"];
        description = "Ciphering algorithm order";
        example = ["NEA0" "NEA1" "NEA2"];
      };
    };

    network_name = {
      full = lib.mkOption {
        type = lib.types.str;
        default = "Open5GS";
        description = "Full network name";
        example = "Open5GS";
      };
      short = lib.mkOption {
        type = lib.types.str;
        default = "Next";
        description = "Short network name";
        example = "Next";
      };
    };

    amf_name = lib.mkOption {
      type = lib.types.str;
      default = "open5gs-amf0";
      description = "AMF name";
      example = "open5gs-amf0";
    };

    time = {
      t3502 = lib.mkOption {
        type = lib.types.nullOr (lib.types.submodule {
          options = {
            value = lib.mkOption {
              type = lib.types.int;
              description = "T3502 timer value";
              example = 720;
            };
          };
        });
        default = null;
        description = "T3502 timer configuration";
      };
      t3512 = lib.mkOption {
        type = lib.types.submodule {
          options = {
            value = lib.mkOption {
              type = lib.types.int;
              default = 540;
              description = "T3512 timer value";
              example = 540;
            };
          };
        };
        default = {value = 540;};
        description = "T3512 timer configuration";
      };
    };
  };

  config = lib.mkIf (open5gsCfg."5g".enable && open5gsCfg."5g".amf.enable) {
    amf = {
      guami = lib.mkDefault [
        {
          plmn_id = {
            mcc = defaultMcc;
            mnc = defaultMnc;
          };
          amf_id = {
            region = 2;
            set = 1;
          };
        }
      ];

      tai = lib.mkDefault [
        {
          plmn_id = {
            mcc = defaultMcc;
            mnc = defaultMnc;
          };
          tac = 1;
        }
      ];

      plmn_support = lib.mkDefault [
        {
          plmn_id = {
            mcc = defaultMcc;
            mnc = defaultMnc;
          };
          s_nssai = [{sst = 1;}];
        }
      ];

      generated = let
        filterNulls = lib.filterAttrs (n: v: v != null);
        # filterNullsRecursive = val:
        #   if lib.isAttrs val
        #   then let
        #     pruned = lib.filterAttrs (_: v: v != null) (lib.mapAttrs (_: filterNullsRecursive) val);
        #   in
        #     if pruned == {}
        #     then null
        #     else pruned
        #   else if lib.isList val
        #   then let
        #     pruned = lib.filter (v: v != null) (map filterNullsRecursive val);
        #   in
        #     if pruned == []
        #     then null
        #     else pruned
        #   else val;

        yamlContent = fltr.filterNullsRecursive {
          logger = {
            file = {path = stripNixStore cfg.logger.file.path;};
            level = defaultLogger;
          };

          global = {
            max = {
              ue = cfg.global.max.ue;
              peer = cfg.global.max.peer;
            };
          };

          amf = {
            sbi = {
              server = cfg.sbi.server;
              client = {
                nrf = cfg.sbi.client.nrf;
                scp = cfg.sbi.client.scp;
                delegated = cfg.sbi.client.delegated;
              };
            };

            ngap = {
              server = cfg.ngap.server;
            };

            metrics = {
              server = cfg.metrics.server;
            };

            guami = cfg.guami;

            tai = cfg.tai;

            plmn_support = cfg.plmn_support;

            access_control = cfg.access_control;

            security = {
              integrity_order = cfg.security.integrity_order;
              ciphering_order = cfg.security.ciphering_order;
            };

            network_name = {
              full = cfg.network_name.full;
              short = cfg.network_name.short;
            };

            amf_name = cfg.amf_name;

            time = {
              t3502 = cfg.time.t3502;
              t3512 = cfg.time.t3512;
            };
          };
        };
      in
        yamlFormat.generate "amf.yaml" yamlContent;
    };
  };
}
