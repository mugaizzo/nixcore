{
  description = "Open5GS AMF YAML generator";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixcore = {
      url = "git+https://gitlab.flux.utah.edu/nixcore/nixcore.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    nixcore,
    ...
  }: let
    forEachSystem =
      nixpkgs.lib.genAttrs nixpkgs.lib.systems.flakeExposed;
  in {
    packages = forEachSystem (system: let
      config = {
        open5gs."5g".enable = true;
        open5gs."5g".amf.enable = true;

        amf.guami = [
          {
            plmn_id = {
              mcc = "888";
              mnc = "33";
            };
            amf_id = {
              region = 2;
              set = 1;
            };
          }
        ];

        amf.tai = [
          {
            plmn_id = {
              mcc = "888";
              mnc = "33";
            };
            tac = 1;
          }
        ];

        amf.plmn_support = [
          {
            plmn_id = {
              mcc = "888";
              mnc = "33";
            };
            s_nssai = [{sst = 1;}];
          }
        ];
      };
      ogs = nixcore.packages.${system}.mkOgsPkg config;
    in {
      inherit ogs;
      default = ogs;
    });
  };
}
