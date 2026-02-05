{
  lib,
  pkgs,
  config,
  ...
}: let
  cfg = config.mme;
  open5gsCfg = config.open5gs;
  yamlFormat = pkgs.formats.yaml {};
in {
  options.mme = {
    generated = lib.mkOption {
      type = lib.types.path;
      description = "Path to generated mme.yaml";
    };

    logger = {
      file = {
        path = lib.mkOption {
          type = lib.types.str;
          default = "open5gs-unstable/var/log/open5gs/mme.log";
          description = ''
            Path to the MME log file.
          '';
          example = "/var/log/open5gs/mme.log";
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

    freeDiameter = lib.mkOption {
      type = lib.types.str;
      default = "open5gs-unstable/etc/freeDiameter/mme.conf";
      description = ''
        Path to freeDiameter configuration file for MME.
      '';
      example = "/etc/freeDiameter/mme.conf";
    };

    s1ap = {
      server = lib.mkOption {
        type = lib.types.listOf (lib.types.submodule {
          options = {
            address = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "S1AP server address";
              example = "127.0.0.2";
            };
            dev = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Network device for S1AP server";
              example = "eth0";
            };
          };
        });
        default = [
          {address = "127.0.0.2";}
        ];
        description = ''
          S1AP server configuration for eNodeB connections.
        '';
      };
    };

    gtpc = {
      server = lib.mkOption {
        type = lib.types.listOf (lib.types.submodule {
          options = {
            address = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "GTP-C server address";
              example = "127.0.0.2";
            };
            dev = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Network device for GTP-C server";
              example = "eth0";
            };
          };
        });
        default = [
          {address = "127.0.0.2";}
        ];
        description = ''
          GTP-C server configuration.
        '';
      };

      client = {
        sgwc = lib.mkOption {
          type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
            options = {
              address = lib.mkOption {
                type = lib.types.str;
                description = "SGW-C address";
                example = "127.0.0.3";
              };
              tac = lib.mkOption {
                type = lib.types.nullOr (lib.types.either lib.types.ints.unsigned (lib.types.listOf lib.types.ints.unsigned));
                default = null;
                description = "Tracking Area Code(s) for SGW-C selection (decimal)";
                example = lib.literalExpression "[26000, 27000]";
              };
              e_cell_id = lib.mkOption {
                type = lib.types.nullOr (lib.types.either lib.types.str (lib.types.listOf lib.types.str));
                default = null;
                description = "E-UTRAN Cell ID(s) for SGW-C selection (hex, 28bit)";
                example = lib.literalExpression ''["abcde01", "12345"]'';
              };
            };
          }));
          default = null;
          description = ''
            SGW-C client configuration. MME connects to SGW-C via GTP-C.
          '';
          example = lib.literalExpression ''[{ address = "127.0.0.3"; }]'';
        };

        smf = lib.mkOption {
          type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
            options = {
              address = lib.mkOption {
                type = lib.types.str;
                description = "SMF address";
                example = "127.0.0.4";
              };
              apn = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
                description = "APN for SMF selection";
                example = "internet";
              };
              tac = lib.mkOption {
                type = lib.types.nullOr (lib.types.either lib.types.ints.unsigned (lib.types.listOf lib.types.ints.unsigned));
                default = null;
                description = "Tracking Area Code(s) for SMF selection (decimal)";
                example = lib.literalExpression "[26000, 27000]";
              };
              e_cell_id = lib.mkOption {
                type = lib.types.nullOr (lib.types.either lib.types.str (lib.types.listOf lib.types.str));
                default = null;
                description = "E-UTRAN Cell ID(s) for SMF selection (hex, 28bit)";
                example = lib.literalExpression ''["abcde01", "12345"]'';
              };
            };
          }));
          default = null;
          description = ''
            SMF client configuration for interworking with 5G core.
          '';
          example = lib.literalExpression ''[{ address = "127.0.0.4"; }]'';
        };

        sgsn = lib.mkOption {
          type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
            options = {
              address = lib.mkOption {
                type = lib.types.either lib.types.str (lib.types.listOf lib.types.str);
                description = "SGSN address(es)";
                example = lib.literalExpression ''["127.0.0.3", "fd69:f21d:873c:fa::2"]'';
              };
              routes = lib.mkOption {
                type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
                  options = {
                    rai = lib.mkOption {
                      type = lib.types.submodule {
                        options = {
                          lai = lib.mkOption {
                            type = lib.types.submodule {
                              options = {
                                plmn_id = lib.mkOption {
                                  type = lib.types.submodule {
                                    options = {
                                      mcc = lib.mkOption {
                                        type = lib.types.ints.unsigned;
                                        description = "Mobile Country Code";
                                        example = 1;
                                      };
                                      mnc = lib.mkOption {
                                        type = lib.types.ints.unsigned;
                                        description = "Mobile Network Code";
                                        example = 1;
                                      };
                                    };
                                  };
                                  description = "PLMN ID";
                                };
                                lac = lib.mkOption {
                                  type = lib.types.ints.unsigned;
                                  description = "Location Area Code";
                                  example = 43690;
                                };
                              };
                            };
                            description = "Location Area Identification";
                          };
                          rac = lib.mkOption {
                            type = lib.types.ints.unsigned;
                            description = "Routing Area Code";
                            example = 187;
                          };
                        };
                      };
                      description = "Routing Area Identification";
                    };
                    ci = lib.mkOption {
                      type = lib.types.ints.unsigned;
                      description = "Cell Identity";
                      example = 1223;
                    };
                  };
                }));
                default = null;
                description = "Routing information for SGSN selection";
              };
              name = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
                description = "SGSN name";
                example = "sgsn.open5gs.org";
              };
              default_route = lib.mkOption {
                type = lib.types.nullOr lib.types.bool;
                default = null;
                description = "Use as default route if no matching RAI+CI found";
                example = true;
              };
            };
          }));
          default = null;
          description = ''
            SGSN client configuration for 2G/3G interworking.
          '';
        };
      };
    };

    sgsap = {
      client = lib.mkOption {
        type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
          options = {
            address = lib.mkOption {
              type = lib.types.either lib.types.str (lib.types.listOf lib.types.str);
              description = "MSC/VLR SCTP server address(es)";
              example = lib.literalExpression ''["127.0.0.88", "10.0.0.88"]'';
            };
            local_address = lib.mkOption {
              type = lib.types.nullOr (lib.types.either lib.types.str (lib.types.listOf lib.types.str));
              default = null;
              description = "Local SCTP address(es) to bind in MME";
              example = lib.literalExpression ''["127.0.0.2", "192.168.1.4"]'';
            };
            map = lib.mkOption {
              type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
                options = {
                  tai = lib.mkOption {
                    type = lib.types.submodule {
                      options = {
                        plmn_id = lib.mkOption {
                          type = lib.types.submodule {
                            options = {
                              mcc = lib.mkOption {
                                type = lib.types.ints.unsigned;
                                description = "Mobile Country Code";
                                example = 1;
                              };
                              mnc = lib.mkOption {
                                type = lib.types.ints.unsigned;
                                description = "Mobile Network Code";
                                example = 1;
                              };
                            };
                          };
                          description = "PLMN ID";
                        };
                        tac = lib.mkOption {
                          type = lib.types.ints.unsigned;
                          description = "Tracking Area Code";
                          example = 4131;
                        };
                      };
                    };
                    description = "Tracking Area Identity";
                  };
                  lai = lib.mkOption {
                    type = lib.types.submodule {
                      options = {
                        plmn_id = lib.mkOption {
                          type = lib.types.submodule {
                            options = {
                              mcc = lib.mkOption {
                                type = lib.types.ints.unsigned;
                                description = "Mobile Country Code";
                                example = 1;
                              };
                              mnc = lib.mkOption {
                                type = lib.types.ints.unsigned;
                                description = "Mobile Network Code";
                                example = 1;
                              };
                            };
                          };
                          description = "PLMN ID";
                        };
                        lac = lib.mkOption {
                          type = lib.types.ints.unsigned;
                          description = "Location Area Code";
                          example = 43691;
                        };
                      };
                    };
                    description = "Location Area Identity";
                  };
                };
              }));
              default = null;
              description = "TAI to LAI mapping";
            };
          };
        }));
        default = null;
        description = ''
          SGs Application Part (SGsAP) client for MSC/VLR connection.
        '';
      };
    };

    metrics = {
      server = lib.mkOption {
        type = lib.types.listOf (lib.types.submodule {
          options = {
            address = lib.mkOption {
              type = lib.types.str;
              description = "Metrics server address";
              example = "127.0.0.2";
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
            address = "127.0.0.2";
            port = 9090;
          }
        ];
        description = "Metrics server configuration";
      };
    };

    gummei = lib.mkOption {
      type = lib.types.listOf (lib.types.submodule {
        options = {
          plmn_id = lib.mkOption {
            type = lib.types.either (lib.types.submodule {
              options = {
                mcc = lib.mkOption {
                  type = lib.types.ints.unsigned;
                  description = "Mobile Country Code";
                  example = 999;
                };
                mnc = lib.mkOption {
                  type = lib.types.ints.unsigned;
                  description = "Mobile Network Code";
                  example = 70;
                };
              };
            }) (lib.types.listOf (lib.types.submodule {
              options = {
                mcc = lib.mkOption {
                  type = lib.types.ints.unsigned;
                  description = "Mobile Country Code";
                  example = 999;
                };
                mnc = lib.mkOption {
                  type = lib.types.ints.unsigned;
                  description = "Mobile Network Code";
                  example = 70;
                };
              };
            }));
            description = "PLMN ID(s)";
          };
          mme_gid = lib.mkOption {
            type = lib.types.either lib.types.ints.unsigned (lib.types.listOf lib.types.ints.unsigned);
            description = "MME Group ID(s)";
            example = 2;
          };
          mme_code = lib.mkOption {
            type = lib.types.either lib.types.ints.unsigned (lib.types.listOf lib.types.ints.unsigned);
            description = "MME Code(s)";
            example = 1;
          };
        };
      });
      default = [
        {
          plmn_id = {
            mcc = 999;
            mnc = 70;
          };
          mme_gid = 2;
          mme_code = 1;
        }
      ];
      description = ''
        Globally Unique MME Identity (GUMMEI) configuration.
      '';
    };

    tai = lib.mkOption {
      type = lib.types.listOf (lib.types.submodule {
        options = {
          plmn_id = lib.mkOption {
            type = lib.types.submodule {
              options = {
                mcc = lib.mkOption {
                  type = lib.types.ints.unsigned;
                  description = "Mobile Country Code";
                  example = 999;
                };
                mnc = lib.mkOption {
                  type = lib.types.ints.unsigned;
                  description = "Mobile Network Code";
                  example = 70;
                };
              };
            };
            description = "PLMN ID";
          };
          tac = lib.mkOption {
            type = lib.types.either lib.types.ints.unsigned (lib.types.listOf lib.types.ints.unsigned);
            description = "Tracking Area Code(s)";
            example = 1;
          };
        };
      });
      default = [
        {
          plmn_id = {
            mcc = 999;
            mnc = 70;
          };
          tac = 1;
        }
      ];
      description = ''
        Tracking Area Identity (TAI) configuration.
      '';
    };

    security = {
      integrity_order = lib.mkOption {
        type = lib.types.listOf (lib.types.enum ["EIA0" "EIA1" "EIA2" "EIA3"]);
        default = ["EIA2" "EIA1" "EIA0"];
        description = ''
          NAS integrity protection algorithm preference order.
        '';
      };

      ciphering_order = lib.mkOption {
        type = lib.types.listOf (lib.types.enum ["EEA0" "EEA1" "EEA2" "EEA3"]);
        default = ["EEA0" "EEA1" "EEA2"];
        description = ''
          NAS ciphering algorithm preference order.
        '';
      };
    };

    network_name = {
      full = lib.mkOption {
        type = lib.types.str;
        default = "Open5GS";
        description = "Full network name";
        example = "My Network";
      };

      short = lib.mkOption {
        type = lib.types.str;
        default = "Next";
        description = "Short network name";
        example = "MyNet";
      };
    };

    mme_name = lib.mkOption {
      type = lib.types.str;
      default = "open5gs-mme0";
      description = "MME name";
      example = "mme1";
    };

    time = {
      t3402 = {
        value = lib.mkOption {
          type = lib.types.nullOr lib.types.ints.positive;
          default = null;
          description = "T3402 timer value in seconds (Periodic TAU)";
          example = 720;
        };
      };

      t3412 = {
        value = lib.mkOption {
          type = lib.types.nullOr lib.types.ints.positive;
          default = null;
          description = "T3412 timer value in seconds (Periodic TAU)";
          example = 3240;
        };
      };

      t3423 = {
        value = lib.mkOption {
          type = lib.types.nullOr lib.types.ints.positive;
          default = null;
          description = "T3423 timer value in seconds";
          example = 720;
        };
      };
    };

    access_control = lib.mkOption {
      type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
        options = {
          default_reject_cause = lib.mkOption {
            type = lib.types.nullOr lib.types.ints.unsigned;
            default = null;
            description = "Default reject cause";
            example = 13;
          };
          plmn_id = lib.mkOption {
            type = lib.types.nullOr (lib.types.submodule {
              options = {
                mcc = lib.mkOption {
                  type = lib.types.ints.unsigned;
                  description = "Mobile Country Code";
                  example = 999;
                };
                mnc = lib.mkOption {
                  type = lib.types.ints.unsigned;
                  description = "Mobile Network Code";
                  example = 70;
                };
                reject_cause = lib.mkOption {
                  type = lib.types.nullOr lib.types.ints.unsigned;
                  default = null;
                  description = "Reject cause for this PLMN";
                  example = 15;
                };
              };
            });
            default = null;
            description = "PLMN-specific access control";
          };
        };
      }));
      default = null;
      description = "Access control configuration";
    };

    hss_map = lib.mkOption {
      type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
        options = {
          plmn_id = lib.mkOption {
            type = lib.types.submodule {
              options = {
                mcc = lib.mkOption {
                  type = lib.types.ints.unsigned;
                  description = "Mobile Country Code";
                  example = 999;
                };
                mnc = lib.mkOption {
                  type = lib.types.ints.unsigned;
                  description = "Mobile Network Code";
                  example = 70;
                };
              };
            };
            description = "PLMN ID";
          };
          realm = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "HSS realm (auto-generated from PLMN if not provided)";
            example = "localdomain";
          };
          host = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "HSS host";
            example = "hss.localdomain";
          };
        };
      }));
      default = null;
      description = "HSS selection mapping by PLMN";
    };

    relative_capacity = lib.mkOption {
      type = lib.types.nullOr lib.types.ints.unsigned;
      default = null;
      description = "Relative capacity for load balancing";
      example = 100;
    };
  };

  config = lib.mkIf (open5gsCfg."4g".enable && open5gsCfg."4g".mme.enable) {
    mme = {
      generated = let
        # Helper to clean up null values from attrsets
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

          mme = filterNulls {
            freeDiameter = cfg.freeDiameter;

            s1ap = {
              server = map filterNulls cfg.s1ap.server;
            };

            gtpc = {
              server = map filterNulls cfg.gtpc.server;
            } // lib.optionalAttrs (cfg.gtpc.client.sgwc != null || cfg.gtpc.client.smf != null || cfg.gtpc.client.sgsn != null) {
              client = filterNulls {
                sgwc = lib.optionalAttrs (cfg.gtpc.client.sgwc != null) (map filterNulls cfg.gtpc.client.sgwc);
                smf = lib.optionalAttrs (cfg.gtpc.client.smf != null) (map filterNulls cfg.gtpc.client.smf);
                sgsn = lib.optionalAttrs (cfg.gtpc.client.sgsn != null) (map filterNulls cfg.gtpc.client.sgsn);
              };
            };

            metrics = {
              server = cfg.metrics.server;
            };

            gummei = cfg.gummei;
            tai = cfg.tai;

            security = {
              integrity_order = cfg.security.integrity_order;
              ciphering_order = cfg.security.ciphering_order;
            };

            network_name = cfg.network_name;
            mme_name = cfg.mme_name;

            time = lib.optionalAttrs (cfg.time.t3402.value != null || cfg.time.t3412.value != null || cfg.time.t3423.value != null) (
              filterNulls {
                t3402 = lib.optionalAttrs (cfg.time.t3402.value != null) {
                  value = cfg.time.t3402.value;
                };
                t3412 = lib.optionalAttrs (cfg.time.t3412.value != null) {
                  value = cfg.time.t3412.value;
                };
                t3423 = lib.optionalAttrs (cfg.time.t3423.value != null) {
                  value = cfg.time.t3423.value;
                };
              }
            );
          } // lib.optionalAttrs (cfg.sgsap.client != null) {
            sgsap = {
              client = map filterNulls cfg.sgsap.client;
            };
          } // lib.optionalAttrs (cfg.access_control != null) {
            access_control = map filterNulls cfg.access_control;
          } // lib.optionalAttrs (cfg.hss_map != null) {
            hss_map = map filterNulls cfg.hss_map;
          } // lib.optionalAttrs (cfg.relative_capacity != null) {
            relative_capacity = cfg.relative_capacity;
          };
        };
      in
        yamlFormat.generate "mme.yaml" yamlContent;
    };
  };
}
