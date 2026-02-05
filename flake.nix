{
  description = "NixCore Configuration Documentation";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    nuschtosSearch = {
      url = "github:NuschtOS/search";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    flake-utils,
    nuschtosSearch,
  }:
    flake-utils.lib.eachDefaultSystem (
      system: let
        pkgs = import nixpkgs {inherit system;};

        # Simple: evaluate module and get the generated config
        buildYaml = module:
          (pkgs.lib.evalModules {
            modules = [
              ./modules/open5gs.nix
              module
              {_module.args.pkgs = pkgs;}
              { open5gs."4g".enable = true;}
              { open5gs."5g".enable = true;}
            ];
          }).config;

        # Import the documentation builder with search
        docs = import ./docs {
          inherit pkgs system;
          smfModule = ./modules/5g/smf-config.nix;
          upfModule = ./modules/5g/upf-config.nix;
          udrModule = ./modules/5g/udr-config.nix;
          udmModule = ./modules/5g/udm-config.nix;
          ausfModule = ./modules/5g/ausf-config.nix;
          bsfModule = ./modules/5g/bsf-config.nix;
          hssModule = ./modules/4g/hss-config.nix;
          nrfModule = ./modules/5g/nrf-config.nix;
          amfModule = ./modules/5g/amf-config.nix;
          nssfModule = ./modules/5g/nssf-config.nix;
          pcfModule = ./modules/5g/pcf-config.nix;
          pcrfModule = ./modules/5g/pcrf-config.nix;
          scpModule = ./modules/5g/scp-config.nix;
          sepp1Module = ./modules/5g/sepp1-config.nix;
          sepp2Module = ./modules/5g/sepp2-config.nix;
          mmeModule = ./modules/4g/mme-config.nix;
          sgwcModule = ./modules/4g/sgwc-config.nix;
          sgwuModule = ./modules/4g/sgwu-config.nix;
          mkNuschtosSearch = nuschtosSearch.packages.${system}.mkSearch;
          mkMultiSearch = nuschtosSearch.packages.${system}.mkMultiSearch;
        };
      in {
        packages = {
          default = docs.docs;
          docs = docs.docs;
          serve = docs.serve-docs;

          # Individual JSON outputs
          smf-options-json = docs.smf-options-json;
          upf-options-json = docs.upf-options-json;
          udr-options-json = docs.udr-options-json;
          udm-options-json = docs.udm-options-json;
          ausf-options-json = docs.ausf-options-json;
          bsf-options-json = docs.bsf-options-json;
          hss-options-json = docs.hss-options-json;
          nrf-options-json = docs.nrf-options-json;
          amf-options-json = docs.amf-options-json;
          nssf-options-json = docs.nssf-options-json;
          pcf-options-json = docs.pcf-options-json;
          pcrf-options-json = docs.pcrf-options-json;
          scp-options-json = docs.scp-options-json;
          sepp1-options-json = docs.sepp1-options-json;
          sepp2-options-json = docs.sepp2-options-json;
          mme-options-json = docs.mme-options-json;
          sgwc-options-json = docs.sgwc-options-json;
          sgwu-options-json = docs.sgwu-options-json;
          search = docs.search;

          # Generate YAML configs with defaults
          smf-yaml = (buildYaml ./modules/5g/smf-config.nix).smf.generated;
          upf-yaml = (buildYaml ./modules/5g/upf-config.nix).upf.generated;
          udr-yaml = (buildYaml ./modules/5g/udr-config.nix).udr.generated;
          udm-yaml = (buildYaml ./modules/5g/udm-config.nix).udm.generated;
          ausf-yaml = (buildYaml ./modules/5g/ausf-config.nix).ausf.generated;
          bsf-yaml = (buildYaml ./modules/5g/bsf-config.nix).bsf.generated;
          hss-yaml = (buildYaml ./modules/4g/hss-config.nix).hss.generated;
          nrf-yaml = (buildYaml ./modules/5g/nrf-config.nix).nrf.generated;
          amf-yaml = (buildYaml ./modules/5g/amf-config.nix).amf.generated;
          nssf-yaml = (buildYaml ./modules/5g/nssf-config.nix).nssf.generated;
          pcf-yaml = (buildYaml ./modules/5g/pcf-config.nix).pcf.generated;
          pcrf-yaml = (buildYaml ./modules/5g/pcrf-config.nix).pcrf.generated;
          scp-yaml = (buildYaml ./modules/5g/scp-config.nix).scp.generated;
          sepp1-yaml = (buildYaml ./modules/5g/sepp1-config.nix).sepp1.generated;
          sepp2-yaml = (buildYaml ./modules/5g/sepp2-config.nix).sepp2.generated;
          mme-yaml = (buildYaml ./modules/4g/mme-config.nix).mme.generated;
          sgwc-yaml = (buildYaml ./modules/4g/sgwc-config.nix).sgwc.generated;
          sgwu-yaml = (buildYaml ./modules/4g/sgwu-config.nix).sgwu.generated;

          # Generate all YAML configs in one package
          all-yaml = pkgs.runCommand "open5gs-configs" {} ''
            mkdir -p $out
            cp ${(buildYaml ./modules/5g/smf-config.nix).smf.generated} $out/smf.yaml
            cp ${(buildYaml ./modules/5g/upf-config.nix).upf.generated} $out/upf.yaml
            cp ${(buildYaml ./modules/5g/udr-config.nix).udr.generated} $out/udr.yaml
            cp ${(buildYaml ./modules/5g/udm-config.nix).udm.generated} $out/udm.yaml
            cp ${(buildYaml ./modules/5g/ausf-config.nix).ausf.generated} $out/ausf.yaml
            cp ${(buildYaml ./modules/5g/bsf-config.nix).bsf.generated} $out/bsf.yaml
            cp ${(buildYaml ./modules/4g/hss-config.nix).hss.generated} $out/hss.yaml
            cp ${(buildYaml ./modules/5g/nrf-config.nix).nrf.generated} $out/nrf.yaml
            cp ${(buildYaml ./modules/5g/amf-config.nix).amf.generated} $out/amf.yaml
            cp ${(buildYaml ./modules/5g/nssf-config.nix).nssf.generated} $out/nssf.yaml
            cp ${(buildYaml ./modules/5g/pcf-config.nix).pcf.generated} $out/pcf.yaml
            cp ${(buildYaml ./modules/5g/pcrf-config.nix).pcrf.generated} $out/pcrf.yaml
            cp ${(buildYaml ./modules/5g/scp-config.nix).scp.generated} $out/scp.yaml
            cp ${(buildYaml ./modules/5g/sepp1-config.nix).sepp1.generated} $out/sepp1.yaml
            cp ${(buildYaml ./modules/5g/sepp2-config.nix).sepp2.generated} $out/sepp2.yaml
            cp ${(buildYaml ./modules/4g/mme-config.nix).mme.generated} $out/mme.yaml
            cp ${(buildYaml ./modules/4g/sgwc-config.nix).sgwc.generated} $out/sgwc.yaml
            cp ${(buildYaml ./modules/4g/sgwu-config.nix).sgwu.generated} $out/sgwu.yaml
          '';
        };

        # Development shell
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            mdbook
            nixos-render-docs
          ];
        };

        # Export configuration builders
        lib = {
          mkSMFConfig = options:
            import ./modules/5g/smf-config.nix {
              inherit pkgs;
              lib = pkgs.lib;
              config = options;
            };
          mkUPFConfig = options:
            import ./modules/5g/upf-config.nix {
              inherit pkgs;
              lib = pkgs.lib;
              config = options;
            };
          mkUDRConfig = options:
            import ./modules/5g/udr-config.nix {
              inherit pkgs;
              lib = pkgs.lib;
              config = options;
            };
          mkAUSFConfig = options:
            import ./modules/5g/ausf-config.nix {
              inherit pkgs;
              lib = pkgs.lib;
              config = options;
            };
          mkBSFConfig = options:
            import ./modules/5g/bsf-config.nix {
              inherit pkgs;
              lib = pkgs.lib;
              config = options;
            };
          mkHSSConfig = options:
            import ./modules/4g/hss-config.nix {
              inherit pkgs;
              lib = pkgs.lib;
              config = options;
            };
          mkNRFConfig = options:
            import ./modules/5g/nrf-config.nix {
              inherit pkgs;
              lib = pkgs.lib;
              config = options;
            };
          mkAMFConfig = options:
            import ./modules/5g/amf-config.nix {
              inherit pkgs;
              lib = pkgs.lib;
              config = options;
            };
          mkNSSFConfig = options:
            import ./modules/5g/nssf-config.nix {
              inherit pkgs;
              lib = pkgs.lib;
              config = options;
            };
          mkPCFConfig = options:
            import ./modules/5g/pcf-config.nix {
              inherit pkgs;
              lib = pkgs.lib;
              config = options;
            };
          mkPCRFConfig = options:
            import ./modules/5g/pcrf-config.nix {
              inherit pkgs;
              lib = pkgs.lib;
              config = options;
            };
          mkSCPConfig = options:
            import ./modules/5g/scp-config.nix {
              inherit pkgs;
              lib = pkgs.lib;
              config = options;
            };
          mkSEPP1Config = options:
            import ./modules/5g/sepp1-config.nix {
              inherit pkgs;
              lib = pkgs.lib;
              config = options;
            };
          mkSEPP2Config = options:
            import ./modules/5g/sepp2-config.nix {
              inherit pkgs;
              lib = pkgs.lib;
              config = options;
            };
          mkMMEConfig = options:
            import ./modules/4g/mme-config.nix {
              inherit pkgs;
              lib = pkgs.lib;
              config = options;
            };
          mkSGWCConfig = options:
            import ./modules/4g/sgwc-config.nix {
              inherit pkgs;
              lib = pkgs.lib;
              config = options;
            };
          mkSGWUConfig = options:
            import ./modules/4g/sgwu-config.nix {
              inherit pkgs;
              lib = pkgs.lib;
              config = options;
            };
        };
      }
    );
}
