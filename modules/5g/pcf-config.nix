{
  lib,
  pkgs,
  config,
  fltr,
  ...
}: let
  cfg = config.pcf;
  open5gsCfg = config.open5gs;
  yamlFormat = pkgs.formats.yaml {};
in {
  options.pcf = {
    generated = lib.mkOption {
      type = lib.types.path;
      description = "Path to generated config.yaml";
    };

    db_uri = lib.mkOption {
      type = lib.types.str;
      default = "mongodb://localhost/open5gs";
      description = "MongoDB URI for PCF database";
      example = "mongodb://localhost/open5gs";
    };

    logger = {
      file = {
        path = lib.mkOption {
          type = lib.types.str;
          default = "/var/log/open5gs/pcf.log";
          description = "Path to the PCF log file.";
          example = "/var/log/open5gs/pcf.log";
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

    pcf = {
      sbi = {
        server = lib.mkOption {
          type = lib.types.listOf (lib.types.submodule {
            options = {
              address = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
                description = "SBI server address";
                example = "127.0.0.13";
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
                example = "open5gs-pcf.svc.local";
              };
            };
          });
          default = [
            {
              address = "127.0.0.13";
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
                  description = "NRF URI for PCF SBI client";
                  example = "http://127.0.0.10:7777";
                };
              };
            }));
            default = null;
            description = "PCF SBI client NRF URIs.";
            example = lib.literalExpression ''[{ uri = "http://127.0.0.10:7777"; }]'';
          };
          scp = lib.mkOption {
            type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
              options = {
                uri = lib.mkOption {
                  type = lib.types.str;
                  description = "SCP URI for PCF SBI client";
                  example = "http://127.0.0.200:7777";
                };
              };
            }));
            default = [{uri = "http://127.0.0.200:7777";}];
            description = "PCF SBI client SCP URIs.";
            example = lib.literalExpression ''[{ uri = "http://127.0.0.200:7777"; }]'';
          };
          delegated = lib.mkOption {
            type = lib.types.nullOr (lib.types.submodule {
              options = {
                nrf = lib.mkOption {
                  type = lib.types.submodule {
                    options = {
                      nfm = lib.mkOption {
                        type = lib.types.nullOr (lib.types.enum ["yes" "no"]);
                        default = null;
                        description = "Delegate NRF management functions";
                        example = "no";
                      };
                      disc = lib.mkOption {
                        type = lib.types.nullOr (lib.types.enum ["yes" "no"]);
                        default = null;
                        description = "Delegate NRF discovery";
                        example = "yes";
                      };
                    };
                  };
                  default = {};
                  description = "NRF delegation options";
                };
                scp = lib.mkOption {
                  type = lib.types.submodule {
                    options = {
                      next = lib.mkOption {
                        type = lib.types.nullOr (lib.types.enum ["yes" "no"]);
                        default = null;
                        description = "Delegate to SCP for next-hop";
                        example = "yes";
                      };
                    };
                  };
                  default = {};
                  description = "SCP delegation options";
                };
              };
            });
            default = null;
            description = "Delegation configuration for SBI client.";
          };
        };
      };

      metrics = {
        server = lib.mkOption {
          type = lib.types.listOf (lib.types.submodule {
            options = {
              address = lib.mkOption {
                type = lib.types.str;
                default = "127.0.0.13";
                description = "Metrics server address";
                example = "0.0.0.0";
              };
              port = lib.mkOption {
                type = lib.types.port;
                default = 9090;
                description = "Metrics server port";
                example = 9091;
              };
            };
          });
          default = [
            {
              address = "127.0.0.13";
              port = 9090;
            }
          ];
          description = "Metrics server configuration.";
        };
      };

      policy = lib.mkOption {
        type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
          options = {
            supi_range = lib.mkOption {
              type = lib.types.nullOr (lib.types.listOf lib.types.str);
              default = null;
              description = "Filter policies by SUPI range. Maximum 16 ranges.";
              example = ["999700000000001-999709999999999" "315010000000001-315010999999999"];
            };
            plmn_id = lib.mkOption {
              type = lib.types.nullOr (lib.types.submodule {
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
              });
              default = null;
              description = "Filter policies by home PLMN-ID.";
            };
            slice = lib.mkOption {
              type = lib.types.listOf (lib.types.submodule {
                options = {
                  sst = lib.mkOption {
                    type = lib.types.ints.between 1 4;
                    description = "Slice/Service Type. Allowed values: 1, 2, 3, 4.";
                    example = 1;
                  };
                  sd = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "Slice Differentiator.";
                    example = "000001";
                  };
                  default_indicator = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "Whether this is the default slice.";
                    example = true;
                  };
                  session = lib.mkOption {
                    type = lib.types.listOf (lib.types.submodule {
                      options = {
                        name = lib.mkOption {
                          type = lib.types.str;
                          description = "DNN/APN name.";
                          example = "internet";
                        };
                        type = lib.mkOption {
                          type = lib.types.ints.between 1 3;
                          description = "PDU session type. 1: IPv4, 2: IPv6, 3: IPv4v6.";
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
                                      description = "Downlink AMBR value.";
                                      example = 1;
                                    };
                                    unit = lib.mkOption {
                                      type = lib.types.ints.between 0 4;
                                      description = "Downlink AMBR unit. 0: bps, 1: Kbps, 2: Mbps, 3: Gbps, 4: Tbps.";
                                      example = 3;
                                    };
                                  };
                                };
                                description = "Downlink AMBR.";
                              };
                              uplink = lib.mkOption {
                                type = lib.types.submodule {
                                  options = {
                                    value = lib.mkOption {
                                      type = lib.types.ints.positive;
                                      description = "Uplink AMBR value.";
                                      example = 1;
                                    };
                                    unit = lib.mkOption {
                                      type = lib.types.ints.between 0 4;
                                      description = "Uplink AMBR unit. 0: bps, 1: Kbps, 2: Mbps, 3: Gbps, 4: Tbps.";
                                      example = 3;
                                    };
                                  };
                                };
                                description = "Uplink AMBR.";
                              };
                            };
                          });
                          default = null;
                          description = "Aggregate Maximum Bit Rate.";
                        };
                        qos = lib.mkOption {
                          type = lib.types.nullOr (lib.types.submodule {
                            options = {
                              index = lib.mkOption {
                                type = lib.types.int;
                                description = "5QI value.";
                                example = 9;
                              };
                              arp = lib.mkOption {
                                type = lib.types.nullOr (lib.types.submodule {
                                  options = {
                                    priority_level = lib.mkOption {
                                      type = lib.types.ints.between 1 15;
                                      description = "ARP priority level (1-15).";
                                      example = 8;
                                    };
                                    pre_emption_vulnerability = lib.mkOption {
                                      type = lib.types.ints.between 1 2;
                                      description = "Pre-emption vulnerability. 1: Disabled, 2: Enabled.";
                                      example = 1;
                                    };
                                    pre_emption_capability = lib.mkOption {
                                      type = lib.types.ints.between 1 2;
                                      description = "Pre-emption capability. 1: Disabled, 2: Enabled.";
                                      example = 1;
                                    };
                                  };
                                });
                                default = null;
                                description = "Allocation and Retention Priority.";
                              };
                            };
                          });
                          default = null;
                          description = "QoS parameters.";
                        };
                        pcc_rule = lib.mkOption {
                          type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
                            options = {
                              qos = lib.mkOption {
                                type = lib.types.submodule {
                                  options = {
                                    index = lib.mkOption {
                                      type = lib.types.int;
                                      description = "5QI value for PCC rule.";
                                      example = 1;
                                    };
                                    arp = lib.mkOption {
                                      type = lib.types.nullOr (lib.types.submodule {
                                        options = {
                                          priority_level = lib.mkOption {
                                            type = lib.types.ints.between 1 15;
                                            description = "ARP priority level (1-15).";
                                            example = 1;
                                          };
                                          pre_emption_vulnerability = lib.mkOption {
                                            type = lib.types.ints.between 1 2;
                                            description = "Pre-emption vulnerability. 1: Disabled, 2: Enabled.";
                                            example = 1;
                                          };
                                          pre_emption_capability = lib.mkOption {
                                            type = lib.types.ints.between 1 2;
                                            description = "Pre-emption capability. 1: Disabled, 2: Enabled.";
                                            example = 1;
                                          };
                                        };
                                      });
                                      default = null;
                                      description = "Allocation and Retention Priority for PCC rule.";
                                    };
                                    mbr = lib.mkOption {
                                      type = lib.types.nullOr (lib.types.submodule {
                                        options = {
                                          downlink = lib.mkOption {
                                            type = lib.types.submodule {
                                              options = {
                                                value = lib.mkOption {
                                                  type = lib.types.ints.positive;
                                                  description = "Downlink MBR value.";
                                                  example = 82;
                                                };
                                                unit = lib.mkOption {
                                                  type = lib.types.ints.between 0 4;
                                                  description = "Downlink MBR unit. 0: bps, 1: Kbps, 2: Mbps, 3: Gbps, 4: Tbps.";
                                                  example = 1;
                                                };
                                              };
                                            };
                                            description = "Downlink MBR.";
                                          };
                                          uplink = lib.mkOption {
                                            type = lib.types.submodule {
                                              options = {
                                                value = lib.mkOption {
                                                  type = lib.types.ints.positive;
                                                  description = "Uplink MBR value.";
                                                  example = 82;
                                                };
                                                unit = lib.mkOption {
                                                  type = lib.types.ints.between 0 4;
                                                  description = "Uplink MBR unit. 0: bps, 1: Kbps, 2: Mbps, 3: Gbps, 4: Tbps.";
                                                  example = 1;
                                                };
                                              };
                                            };
                                            description = "Uplink MBR.";
                                          };
                                        };
                                      });
                                      default = null;
                                      description = "Maximum Bit Rate for PCC rule.";
                                    };
                                    gbr = lib.mkOption {
                                      type = lib.types.nullOr (lib.types.submodule {
                                        options = {
                                          downlink = lib.mkOption {
                                            type = lib.types.submodule {
                                              options = {
                                                value = lib.mkOption {
                                                  type = lib.types.ints.positive;
                                                  description = "Downlink GBR value.";
                                                  example = 82;
                                                };
                                                unit = lib.mkOption {
                                                  type = lib.types.ints.between 0 4;
                                                  description = "Downlink GBR unit. 0: bps, 1: Kbps, 2: Mbps, 3: Gbps, 4: Tbps.";
                                                  example = 1;
                                                };
                                              };
                                            };
                                            description = "Downlink GBR.";
                                          };
                                          uplink = lib.mkOption {
                                            type = lib.types.submodule {
                                              options = {
                                                value = lib.mkOption {
                                                  type = lib.types.ints.positive;
                                                  description = "Uplink GBR value.";
                                                  example = 82;
                                                };
                                                unit = lib.mkOption {
                                                  type = lib.types.ints.between 0 4;
                                                  description = "Uplink GBR unit. 0: bps, 1: Kbps, 2: Mbps, 3: Gbps, 4: Tbps.";
                                                  example = 1;
                                                };
                                              };
                                            };
                                            description = "Uplink GBR.";
                                          };
                                        };
                                      });
                                      default = null;
                                      description = "Guaranteed Bit Rate for PCC rule.";
                                    };
                                  };
                                };
                                description = "QoS parameters for PCC rule.";
                              };
                              flow = lib.mkOption {
                                type = lib.types.nullOr (lib.types.listOf (lib.types.submodule {
                                  options = {
                                    direction = lib.mkOption {
                                      type = lib.types.ints.between 1 2;
                                      description = "Flow direction. 1: UL, 2: DL.";
                                      example = 2;
                                    };
                                    description = lib.mkOption {
                                      type = lib.types.str;
                                      description = "Flow filter description.";
                                      example = "permit out icmp from any to assigned";
                                    };
                                  };
                                }));
                                default = null;
                                description = "Flow filters for PCC rule.";
                              };
                            };
                          }));
                          default = null;
                          description = "PCC rules for this session.";
                        };
                      };
                    });
                    default = [];
                    description = "Session configurations for this slice.";
                  };
                };
              });
              default = [];
              description = "Slice configurations for this policy.";
            };
          };
        }));
        default = null;
        description = "PCF policy configuration for UE Home PLMN and SUPI range based policies.";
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
            description = "TLS server private key path";
            example = "open5gs-unstable/etc/open5gs/tls/pcf.key";
          };
          cert = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "TLS server certificate path";
            example = "open5gs-unstable/etc/open5gs/tls/pcf.crt";
          };
          sslkeylogfile = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "TLS server SSL key log file path";
            example = "open5gs-unstable/var/log/open5gs/tls/pcf-server-sslkeylog.log";
          };
          verify_client = lib.mkOption {
            type = lib.types.nullOr lib.types.bool;
            default = null;
            description = "Enable TLS client verification";
            example = true;
          };
          verify_client_cacert = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "TLS client CA certificate path";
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
            description = "TLS client CA certificate path";
            example = "open5gs-unstable/etc/open5gs/tls/ca.crt";
          };
          client_sslkeylogfile = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "TLS client SSL key log file path";
            example = "open5gs-unstable/var/log/open5gs/tls/pcf-client-sslkeylog.log";
          };
          client_private_key = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "TLS client private key path";
            example = "open5gs-unstable/etc/open5gs/tls/pcf.key";
          };
          client_cert = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "TLS client certificate path";
            example = "open5gs-unstable/etc/open5gs/tls/pcf.crt";
          };
        };
      };
    };
  };

  config = lib.mkIf (open5gsCfg."5g".enable && open5gsCfg."5g".pcf.enable) {
    pcf = {
      generated = let
        # filterNulls = lib.filterAttrs (n: v: v != null);

        # filterNullsRecursive = attrs:
        #   lib.pipe attrs [
        #     (lib.filterAttrs (n: v: v != null))
        #     (lib.mapAttrs (n: v:
        #       if builtins.isAttrs v
        #       then filterNullsRecursive v
        #       else v))
        #   ];
        #

        # buildPolicy = policy:
        #   filterNulls {
        #     supi_range = policy.supi_range;
        #     plmn_id =
        #       if policy.plmn_id != null
        #       then {
        #         mcc = policy.plmn_id.mcc;
        #         mnc = policy.plmn_id.mnc;
        #       }
        #       else null;
        #     slice = map (s:
        #       filterNulls {
        #         sst = s.sst;
        #         sd = s.sd;
        #         default_indicator = s.default_indicator;
        #         session = map (sess:
        #           filterNulls {
        #             name = sess.name;
        #             type = sess.type;
        #             ambr =
        #               if sess.ambr != null
        #               then {
        #                 downlink = {
        #                   value = sess.ambr.downlink.value;
        #                   unit = sess.ambr.downlink.unit;
        #                 };
        #                 uplink = {
        #                   value = sess.ambr.uplink.value;
        #                   unit = sess.ambr.uplink.unit;
        #                 };
        #               }
        #               else null;
        #             qos =
        #               if sess.qos != null
        #               then
        #                 filterNulls {
        #                   index = sess.qos.index;
        #                   arp =
        #                     if sess.qos.arp != null
        #                     then {
        #                       priority_level = sess.qos.arp.priority_level;
        #                       pre_emption_vulnerability = sess.qos.arp.pre_emption_vulnerability;
        #                       pre_emption_capability = sess.qos.arp.pre_emption_capability;
        #                     }
        #                     else null;
        #                 }
        #               else null;
        #             pcc_rule =
        #               if sess.pcc_rule != null
        #               then
        #                 map (rule:
        #                   filterNulls {
        #                     qos = filterNulls {
        #                       index = rule.qos.index;
        #                       arp =
        #                         if rule.qos.arp != null
        #                         then {
        #                           priority_level = rule.qos.arp.priority_level;
        #                           pre_emption_vulnerability = rule.qos.arp.pre_emption_vulnerability;
        #                           pre_emption_capability = rule.qos.arp.pre_emption_capability;
        #                         }
        #                         else null;
        #                       mbr =
        #                         if rule.qos.mbr != null
        #                         then {
        #                           downlink = {
        #                             value = rule.qos.mbr.downlink.value;
        #                             unit = rule.qos.mbr.downlink.unit;
        #                           };
        #                           uplink = {
        #                             value = rule.qos.mbr.uplink.value;
        #                             unit = rule.qos.mbr.uplink.unit;
        #                           };
        #                         }
        #                         else null;
        #                       gbr =
        #                         if rule.qos.gbr != null
        #                         then {
        #                           downlink = {
        #                             value = rule.qos.gbr.downlink.value;
        #                             unit = rule.qos.gbr.downlink.unit;
        #                           };
        #                           uplink = {
        #                             value = rule.qos.gbr.uplink.value;
        #                             unit = rule.qos.gbr.uplink.unit;
        #                           };
        #                         }
        #                         else null;
        #                     };
        #                     flow = rule.flow;
        #                   }) sess.pcc_rule
        #               else null;
        #           }) s.session;
        #       }) policy.slice;
        #   };

        # clientAttrs =
        #   lib.optionalAttrs (cfg.pcf.sbi.client.nrf != null) {
        #     nrf = cfg.pcf.sbi.client.nrf;
        #   }
        #   // lib.optionalAttrs (cfg.pcf.sbi.client.scp != null) {
        #     scp = cfg.pcf.sbi.client.scp;
        #   }
        #   // lib.optionalAttrs (cfg.pcf.sbi.client.delegated != null) {
        #     delegated = filterNullsRecursive {
        #       nrf = {
        #         nfm = cfg.pcf.sbi.client.delegated.nrf.nfm;
        #         disc = cfg.pcf.sbi.client.delegated.nrf.disc;
        #       };
        #       scp = {
        #         next = cfg.pcf.sbi.client.delegated.scp.next;
        #       };
        #     };
        #   };
        #
        yamlContent = fltr.filterNullsRecursive {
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
          pcf =
            {
              sbi = {
                  server = cfg.pcf.sbi.server;
                  client = cfg.pcf.sbi.client;
                };
              metrics = {
                server = cfg.pcf.metrics.server;
              };
            }
            // lib.optionalAttrs (cfg.pcf.policy != null) {
              policy = cfg.pcf.policy;
            };
          default = {
            tls = {
              server =  cfg.default.tls.server;
              client =  cfg.default.tls.client;
            };
          };
        };
      in
        yamlFormat.generate "pcf.yaml" yamlContent;
    };
  };
}
