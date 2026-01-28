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
              module
              {_module.args.pkgs = pkgs;}
            ];
          }).config;

        # Import the documentation builder with search
        docs = import ./docs {
          inherit pkgs system;
          smfModule = ./modules/smf-config.nix;
          upfModule = ./modules/upf-config.nix;
          udrModule = ./modules/udr-config.nix;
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
          search = docs.search;

          # Generate YAML configs with defaults
          smf-yaml = (buildYaml ./modules/smf-config.nix).smf.generated;
          upf-yaml = (buildYaml ./modules/upf-config.nix).upf.generated;
          udr-yaml = (buildYaml ./modules/udr-config.nix).udr.generated;

          # Generate all YAML configs in one package
          all-yaml = pkgs.runCommand "open5gs-configs" {} ''
            mkdir -p $out
            cp ${(buildYaml ./modules/smf-config.nix).smf.generated} $out/smf.yaml
            cp ${(buildYaml ./modules/upf-config.nix).upf.generated} $out/upf.yaml
            cp ${(buildYaml ./modules/udr-config.nix).udr.generated} $out/udr.yaml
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
          mkSMFConfig = import ./modules/smf-config.nix;
          mkUPFConfig = import ./modules/upf-config.nix;
          mkUDRConfig = import ./modules/udr-config.nix;
        };
      }
    );
}
