{
  description = "Open5GS AMF YAML generator";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { nixpkgs, ... }:
    let
      forEachSystem =
        nixpkgs.lib.genAttrs nixpkgs.lib.systems.flakeExposed;
    in {
      packages = forEachSystem (system:
        let
          pkgs = import nixpkgs { inherit system; };
          lib = pkgs.lib;
          amfEval = lib.evalModules {
            modules = [
              { _module.args = { inherit pkgs lib; }; }
              ../../modules/open5gs.nix
              ../../modules/5g/amf-config.nix
              {
                open5gs."5g".enable = true;
                open5gs."5g".amf.enable = true;

                amf.guami = [
                  {
                    plmn_id = { mcc = "888"; mnc = "33"; };
                    amf_id = { region = 2; set = 1; };
                  }
                ];

                amf.tai = [
                  {
                    plmn_id = { mcc = "888"; mnc = "33"; };
                    tac = 1;
                  }
                ];

                amf.plmn_support = [
                  {
                    plmn_id = { mcc = "888"; mnc = "33"; };
                    s_nssai = [{ sst = 1; }];
                  }
                ];
              }
            ];
          };
        in rec {
          amf-yaml = pkgs.stdenv.mkDerivation {
            name = "amf-yaml";
            buildCommand = ''
              cp ${amfEval.config.amf.generated} $out
            '';
          };
          default = amf-yaml;
        });
    };
}
