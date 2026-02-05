{
  lib,
  pkgs,
  config,
  ...
}: let
  cfg = config.pcrf;
  open5gsCfg = config.open5gs;
  yamlFormat = pkgs.formats.yaml {};
in {
  options.pcrf = {
    generated = lib.mkOption {
      type = lib.types.path;
      description = "Path to generated pcrf.yaml";
    };

    db_uri = lib.mkOption {
      type = lib.types.str;
      default = "mongodb://localhost/open5gs";
      description = ''
        MongoDB database URI for PCRF.
      '';
      example = "mongodb://localhost/open5gs";
    };

    logger = {
      file = {
        path = lib.mkOption {
          type = lib.types.str;
          default = "@localstatedir@/log/open5gs/pcrf.log";
          description = ''
            Path to the PCRF log file.
          '';
          example = "/var/log/open5gs/pcrf.log";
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

    pcrf = {
      freeDiameter = lib.mkOption {
        type = lib.types.str;
        default = "@sysconfdir@/freeDiameter/pcrf.conf";
        description = ''
          Path to freeDiameter configuration file for PCRF (without /nix/store hash).
        '';
        example = "open5gs-unstable/etc/freeDiameter/pcrf.conf";
      };

      metrics = {
        server = lib.mkOption {
          type = lib.types.listOf (lib.types.submodule {
            options = {
              address = lib.mkOption {
                type = lib.types.str;
                description = "Metrics server address";
                example = "127.0.0.9";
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
              address = "127.0.0.9";
              port = 9090;
            }
          ];
          description = ''
            Metrics server configuration for PCRF.
          '';
        };
      };
    };

    policy = lib.mkOption {
      type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
        options = {
          supi_range = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            description = ''
              One or more ranges of SUPIs (IMSI) to which this policy applies.
              Format: start-end (e.g., "999700000000001-999709999999999")
            '';
            example = ["999700000000001-999709999999999" "315010000000001-315010999999999"];
          };

          session = lib.mkOption {
            type = lib.types.listOf (lib.types.submodule {
              options = {
                name = lib.mkOption {
                  type = lib.types.str;
                  description = "Data Network Name (DNN/APN)";
                  example = "internet";
                };

                type = lib.mkOption {
                  type = lib.types.enum [1 2 3];
                  description = ''
                    IP type: 1 = IPv4, 2 = IPv6, 3 = IPv4v6
                  '';
                  example = 3;
                };

                ambr = lib.mkOption {
                  type = lib.types.nullOr (lib.types.submodule {
                    options = {
                      downlink = lib.mkOption {
                        type = lib.types.submodule {
                          options = {
                            value = lib.mkOption {
                              type = lib.types.ints.positive;
                              description = "Downlink bandwidth value";
                              example = 1;
                            };
                            unit = lib.mkOption {
                              type = lib.types.enum [0 1 2 3 4];
                              description = "Unit: 0=bps, 1=Kbps, 2=Mbps, 3=Gbps, 4=Tbps";
                              example = 3;
                            };
                          };
                        };
                        description = "Aggregate Maximum Bit Rate (AMBR) for downlink";
                      };
                      uplink = lib.mkOption {
                        type = lib.types.submodule {
                          options = {
                            value = lib.mkOption {
                              type = lib.types.ints.positive;
                              description = "Uplink bandwidth value";
                              example = 1;
                            };
                            unit = lib.mkOption {
                              type = lib.types.enum [0 1 2 3 4];
                              description = "Unit: 0=bps, 1=Kbps, 2=Mbps, 3=Gbps, 4=Tbps";
                              example = 3;
                            };
                          };
                        };
                        description = "Aggregate Maximum Bit Rate (AMBR) for uplink";
                      };
                    };
                  });
                  default = null;
                  description = "Aggregate Maximum Bit Rate configuration";
                };

                qos = lib.mkOption {
                  type = lib.types.nullOr (lib.types.submodule {
                    options = {
                      index = lib.mkOption {
                        type = lib.types.enum [1 2 3 4 5 6 7 8 9 65 66 67 69 70 71 72 73 74 75 76 79 80 82 83 84 85 86];
                        description = ''
                          QoS Class Identifier (QCI/5QI).
                          Allowed values: 1,2,3,4,65,66,67,75,71,72,73,74,76,5,6,7,8,9,69,70,79,80,82,83,84,85,86
                        '';
                        example = 9;
                      };
                      arp = lib.mkOption {
                        type = lib.types.submodule {
                          options = {
                            priority_level = lib.mkOption {
                              type = lib.types.ints.between 1 15;
                              description = "Priority level (1-15)";
                              example = 8;
                            };
                            pre_emption_vulnerability = lib.mkOption {
                              type = lib.types.enum [1 2];
                              description = "Pre-emption vulnerability: 1=Disabled, 2=Enabled";
                              example = 1;
                            };
                            pre_emption_capability = lib.mkOption {
                              type = lib.types.enum [1 2];
                              description = "Pre-emption capability: 1=Disabled, 2=Enabled";
                              example = 1;
                            };
                          };
                        };
                        description = "Allocation and Retention Priority (ARP)";
                      };
                    };
                  });
                  default = null;
                  description = "QoS configuration for the session";
                };

                pcc_rule = lib.mkOption {
                  type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
                    options = {
                      qos = lib.mkOption {
                        type = lib.types.submodule {
                          options = {
                            index = lib.mkOption {
                              type = lib.types.enum [1 2 3 4 5 6 7 8 9 65 66 67 69 70 71 72 73 74 75 76 79 80 82 83 84 85 86];
                              description = "QoS Class Identifier (QCI/5QI)";
                              example = 1;
                            };
                            arp = lib.mkOption {
                              type = lib.types.submodule {
                                options = {
                                  priority_level = lib.mkOption {
                                    type = lib.types.ints.between 1 15;
                                    description = "Priority level (1-15)";
                                    example = 1;
                                  };
                                  pre_emption_vulnerability = lib.mkOption {
                                    type = lib.types.enum [1 2];
                                    description = "Pre-emption vulnerability: 1=Disabled, 2=Enabled";
                                    example = 1;
                                  };
                                  pre_emption_capability = lib.mkOption {
                                    type = lib.types.enum [1 2];
                                    description = "Pre-emption capability: 1=Disabled, 2=Enabled";
                                    example = 1;
                                  };
                                };
                              };
                              description = "Allocation and Retention Priority (ARP)";
                            };
                            mbr = lib.mkOption {
                              type = lib.types.nullOr (lib.types.submodule {
                                options = {
                                  downlink = lib.mkOption {
                                    type = lib.types.submodule {
                                      options = {
                                        value = lib.mkOption {
                                          type = lib.types.ints.positive;
                                          description = "Maximum Bit Rate downlink value";
                                          example = 82;
                                        };
                                        unit = lib.mkOption {
                                          type = lib.types.enum [0 1 2 3 4];
                                          description = "Unit: 0=bps, 1=Kbps, 2=Mbps, 3=Gbps, 4=Tbps";
                                          example = 1;
                                        };
                                      };
                                    };
                                    description = "Maximum Bit Rate for downlink";
                                  };
                                  uplink = lib.mkOption {
                                    type = lib.types.submodule {
                                      options = {
                                        value = lib.mkOption {
                                          type = lib.types.ints.positive;
                                          description = "Maximum Bit Rate uplink value";
                                          example = 82;
                                        };
                                        unit = lib.mkOption {
                                          type = lib.types.enum [0 1 2 3 4];
                                          description = "Unit: 0=bps, 1=Kbps, 2=Mbps, 3=Gbps, 4=Tbps";
                                          example = 1;
                                        };
                                      };
                                    };
                                    description = "Maximum Bit Rate for uplink";
                                  };
                                };
                              });
                              default = null;
                              description = "Maximum Bit Rate (MBR) configuration";
                            };
                            gbr = lib.mkOption {
                              type = lib.types.nullOr (lib.types.submodule {
                                options = {
                                  downlink = lib.mkOption {
                                    type = lib.types.submodule {
                                      options = {
                                        value = lib.mkOption {
                                          type = lib.types.ints.positive;
                                          description = "Guaranteed Bit Rate downlink value";
                                          example = 82;
                                        };
                                        unit = lib.mkOption {
                                          type = lib.types.enum [0 1 2 3 4];
                                          description = "Unit: 0=bps, 1=Kbps, 2=Mbps, 3=Gbps, 4=Tbps";
                                          example = 1;
                                        };
                                      };
                                    };
                                    description = "Guaranteed Bit Rate for downlink";
                                  };
                                  uplink = lib.mkOption {
                                    type = lib.types.submodule {
                                      options = {
                                        value = lib.mkOption {
                                          type = lib.types.ints.positive;
                                          description = "Guaranteed Bit Rate uplink value";
                                          example = 82;
                                        };
                                        unit = lib.mkOption {
                                          type = lib.types.enum [0 1 2 3 4];
                                          description = "Unit: 0=bps, 1=Kbps, 2=Mbps, 3=Gbps, 4=Tbps";
                                          example = 1;
                                        };
                                      };
                                    };
                                    description = "Guaranteed Bit Rate for uplink";
                                  };
                                };
                              });
                              default = null;
                              description = "Guaranteed Bit Rate (GBR) configuration";
                            };
                          };
                        };
                        description = "QoS configuration for the PCC rule";
                      };

                      flow = lib.mkOption {
                        type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
                          options = {
                            direction = lib.mkOption {
                              type = lib.types.enum [1 2];
                              description = "Flow direction: 1=downlink, 2=uplink";
                              example = 2;
                            };
                            description = lib.mkOption {
                              type = lib.types.str;
                              description = ''
                                Flow description using IPFilterRule format.
                                Examples:
                                - "permit out icmp from any to assigned"
                                - "permit out udp from 10.200.136.98/32 23455 to assigned 1-65535"
                              '';
                              example = "permit out icmp from any to assigned";
                            };
                          };
                        }));
                        default = null;
                        description = "Flow rules for the PCC rule";
                      };
                    };
                  }));
                  default = null;
                  description = ''
                    Policy and Charging Control (PCC) rules for the session.
                    Defines detailed QoS, flow filtering, and bandwidth policies.
                  '';
                };
              };
            });
            description = "Session configurations based on DNN/APN";
          };
        };
      }));
      default = null;
      description = ''
        PCRF Policy Configuration: SUPI Range Based Policies.

        This configuration applies policies based solely on the UE's SUPI range.
        Each policy defines one or more SUPI ranges and associated session configurations
        for different DNNs (Data Network Names).

        Example:
        ```nix
        policy = [
          {
            supi_range = [
              "999700000000001-999709999999999"
              "315010000000001-315010999999999"
            ];
            session = [
              {
                name = "internet";
                type = 3;  # IPv4v6
                ambr = {
                  downlink = { value = 1; unit = 3; };  # 1 Gbps
                  uplink = { value = 1; unit = 3; };
                };
                qos = {
                  index = 9;
                  arp = {
                    priority_level = 8;
                    pre_emption_vulnerability = 1;
                    pre_emption_capability = 1;
                  };
                };
              }
            ];
          }
        ];
      ``` 
      '';
    };
  };

  config = lib.mkIf (open5gsCfg."5g".enable && open5gsCfg."5g".pcrf.enable) {
    pcrf = {
      generated = let
        # Helper to clean up null values from attrsets
        filterNulls = lib.filterAttrs (n: v: v != null);

        # Recursively filter nulls from nested structures
        deepFilterNulls = value:
          if lib.isAttrs value
          then lib.mapAttrs (n: v: deepFilterNulls v) (filterNulls value)
          else if lib.isList value
          then map deepFilterNulls value
          else value;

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

          pcrf = {
            freeDiameter = cfg.pcrf.freeDiameter;
            metrics = {
              server = cfg.pcrf.metrics.server;
            };
          };
        } // lib.optionalAttrs (cfg.policy != null) {
          policy = map deepFilterNulls cfg.policy;
        };
      in
        yamlFormat.generate "pcrf.yaml" yamlContent;
    };
  };
}
