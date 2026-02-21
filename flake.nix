{
  description = "NixCore Configuration Documentation";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    nuschtosSearch = {
      url = "github:NuschtOS/search";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ogsPkg.url = "git+https://gitlab.flux.utah.edu/nixcore/nixcore_pkgs.git?dir=open5gs";
  };

  outputs = {
    self,
    nixpkgs,
    flake-utils,
    nuschtosSearch,
    ogsPkg,
  }:
    flake-utils.lib.eachDefaultSystem (
      system: let
        pkgs = import nixpkgs {inherit system;};

        # Evaluate module and get the generated config
        cfg =
          (nixpkgs.lib.evalModules {
            modules = [
              ./modules/open5gs.nix
              {_module.args.pkgs = pkgs;}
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
        packages = let
          # Generate all YAML configs in one package
          generated = cfg.open5gs.generated;
          allYaml = pkgs.runCommand "open5gs-configs" {} ''
            mkdir -p $out
            ${nixpkgs.lib.concatStringsSep "\n" (map (name: "cp ${generated.${name}} $out/${name}.yaml.in") (builtins.attrNames generated))}
          '';
          mkOgsPkg = import ./lib/mkOgsPkg.nix {
            inherit nixpkgs pkgs system ogsPkg;
            modulesPath = ./modules;
          };
        in {
          default = docs.docs;
          docs = docs.docs;
          serve = docs.serve-docs;

          inherit mkOgsPkg;
          ogsPkg = mkOgsPkg {};

          mongodb = pkgs.mongodb;
          mongosh = pkgs.mongosh;

          # All yaml configs
          all-yaml = allYaml;
        };

        # Development shell
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            mdbook
            nixos-render-docs
          ];
        };

        formatter = pkgs.nixfmt;
      }
    );
}
