{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.open5gs;
  generatedNFNames = [
    "mme"
    "hss"
    "sgwc"
    "sgwu"
    "amf"
    "smf"
    "upf"
    "pcf"
    "udr"
    "udm"
    "nrf"
    "nssf"
    "ausf"
    "bsf"
    "scp"
    "pcrf"
    "sepp1"
    "sepp2"
  ];
in {
  imports = [
    # 4G modules
    ./4g/mme-config.nix
    ./4g/hss-config.nix
    ./4g/sgwc-config.nix
    ./4g/sgwu-config.nix

    # 5G modules
    ./5g/amf-config.nix
    ./5g/smf-config.nix
    ./5g/upf-config.nix
    ./5g/pcf-config.nix
    ./5g/udr-config.nix
    ./5g/udm-config.nix
    ./5g/nrf-config.nix
    ./5g/nssf-config.nix
    ./5g/ausf-config.nix
    ./5g/sepp1-config.nix
    ./5g/sepp2-config.nix
    ./5g/bsf-config.nix
    ./5g/scp-config.nix
    ./5g/pcrf-config.nix
  ];

  options.open5gs = {
    package = {
      src = lib.mkOption {
        type = lib.types.nullOr (lib.types.either lib.types.path lib.types.attrs);
        default = null;
        description = ''
          Override the Open5GS source used to build the package.
          By default, the source pinned in nixcore's flake.lock is used.

          Accepts any Nix path-like value:

          - A local checkout:
            open5gs.package.src = /home/user/open5gs;

          - A specific tag or commit fetched from GitHub (recommended):
            open5gs.package.src = pkgs.fetchFromGitHub {
              owner = "myorg";
              repo  = "open5gs";
              rev   = "v2.7.2";        # tag or full commit hash
              hash  = "sha256-...";    # run with hash="" to get the correct value
            };

          - A git remote (pure eval requires a locked rev):
            open5gs.package.src = builtins.fetchGit {
              url = "https://gitlab.com/myorg/open5gs";
              ref = "my-feature-branch";
              rev = "abc123...";       # full commit hash, required in pure eval
            };

          When set, this path replaces the default open5gs-src
          before the build starts. No flake input changes are needed
          on the consumer side.

          To find the correct hash:
            nix flake prefetch "github:myorg/open5gs/my-branch"
        '';
        example = lib.literalExpression ''
          pkgs.fetchFromGitHub {
            owner = "open5gs";
            repo  = "open5gs";
            rev   = "v2.7.2";
            hash  = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
          }
        '';
      };
    };

    generated = lib.mkOption {
      default = {};
      type = lib.types.attrsOf lib.types.path;
      description = "Generated Open5GS YAML files keyed by network function name.";
    };

    common = {
      plmn = {
        mcc = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = "999";
          description = "Default Mobile Country Code used across network functions when set; otherwise functions use their own configuration or built-in defaults.";
          example = "999";
        };
        mnc = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = "70";
          description = "Default Mobile Network Code used across network functions when set; otherwise functions use their own configuration or built-in defaults.";
          example = "70";
        };
      };

      logger = {
        level = lib.mkOption {
          type = lib.types.nullOr (lib.types.enum ["fatal" "error" "warn" "info" "debug" "trace"]);
          default = null;
          description = "Default log level for all network functions";
        };
      };
    };

    "4g" = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Open5GS 4G/EPC network functions";
      };

      mme = {
        enable = lib.mkEnableOption "MME (Mobility Management Entity)";
      };

      hss = {
        enable = lib.mkEnableOption "HSS (Home Subscriber Server)";
      };

      sgwc = {
        enable = lib.mkEnableOption "SGW-C (Serving Gateway Control Plane)";
      };

      sgwu = {
        enable = lib.mkEnableOption "SGW-U (Serving Gateway User Plane)";
      };
    };

    "5g" = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Open5GS 4G/EPC network functions";
      };

      amf = {
        enable = lib.mkEnableOption "AMF (Access and Mobility Management Function)";
      };

      smf = {
        enable = lib.mkEnableOption "SMF (Session Management Function)";
      };

      upf = {
        enable = lib.mkEnableOption "UPF (User Plane Function)";
      };

      pcf = {
        enable = lib.mkEnableOption "PCF (Policy Control Function)";
      };

      udr = {
        enable = lib.mkEnableOption "UDR (Unified Data Repository)";
      };

      udm = {
        enable = lib.mkEnableOption "UDM (Unified Data Management)";
      };

      nrf = {
        enable = lib.mkEnableOption "NRF (Network Repository Function)";
      };

      nssf = {
        enable = lib.mkEnableOption "NSSF (Network Slice Selection Function)";
      };

      ausf = {
        enable = lib.mkEnableOption "AUSF (Authentication Server Function)";
      };

      sepp1 = {
        enable = lib.mkEnableOption "SEPP1 (Security Edge Protection Proxy 1)";
      };

      sepp2 = {
        enable = lib.mkEnableOption "SEPP2 (Security Edge Protection Proxy 2)";
      };
      bsf = {
        enable = lib.mkEnableOption "BSF (Binding Support Function)";
      };

      scp = {
        enable = lib.mkEnableOption "SCP (Service Communication Proxy)";
      };

      pcrf = {
        enable = lib.mkEnableOption "PCRF (Policy and Charging Rule Function)";
      };
    };
  };

  config = lib.mkMerge [
    # Auto-enable individual NFs when 4G is enabled
    (lib.mkIf cfg."4g".enable {
      open5gs."4g" = {
        mme.enable = lib.mkDefault true;
        hss.enable = lib.mkDefault true;
        sgwc.enable = lib.mkDefault true;
        sgwu.enable = lib.mkDefault true;
      };
    })

    # Auto-enable individual NFs when 5G is enabled
    (lib.mkIf cfg."5g".enable {
      open5gs."5g" = {
        amf.enable = lib.mkDefault true;
        smf.enable = lib.mkDefault true;
        upf.enable = lib.mkDefault true;
        pcf.enable = lib.mkDefault true;
        udr.enable = lib.mkDefault true;
        udm.enable = lib.mkDefault true;
        nrf.enable = lib.mkDefault true;
        nssf.enable = lib.mkDefault true;
        ausf.enable = lib.mkDefault true;
        bsf.enable = lib.mkDefault true;
        scp.enable = lib.mkDefault true;
        pcrf.enable = lib.mkDefault true;
        sepp1.enable = lib.mkDefault true;
        sepp2.enable = lib.mkDefault true;
      };
    })

    # Expose all generated YAML paths in one attrset for easy consumption
    {
      open5gs.generated = lib.filterAttrs (_: v: v != null) (
        builtins.listToAttrs (map (nf: {
            name = nf;
            value = lib.attrByPath [nf "generated"] null config;
          })
          generatedNFNames)
      );
    }
  ];
}
