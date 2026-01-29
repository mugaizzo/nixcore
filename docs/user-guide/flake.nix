{
  description = "Example Open5GS config with UPF, SMF, UDR and mnc=456";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixcore.url = "git+https://gitlab.flux.utah.edu/mugahed/nixcore_doc.git";
  };

  outputs = {
    self,
    nixpkgs,
    nixcore,
    ...
  }: let
    system = "x86_64-linux";
    pkgs = import nixpkgs {inherit system;};
    # Simple: evaluate module and get the generated config
    buildYaml = module:
      (pkgs.lib.evalModules {
        modules = [
          module
          {_module.args.pkgs = pkgs;}
        ];
      }).config;

    # upfConfig = buildYaml nixcore.lib.${system}.mkUPFConfig {
    #   inherit pkgs;
    #   lib = pkgs.lib;
    #   config = {};
    #   mnc = "456";
    # };
    # udrConfig = buildYaml nixcore.lib.${system}.mkUDRConfig {
    #   inherit pkgs;
    #   lib = pkgs.lib;
    #   config = {};
    #   mnc = "456";
    # };
    smfConfig =
      buildYaml
      (nixcore.lib.${system}.mkSMFConfig {
        mnc = "456";
      }).smf.generated;
  in {
    packages.${system}.open5gs-configs = pkgs.runCommand "open5gs-configs" {} ''
      mkdir -p $out
      cp ${smfConfig} $out/smf.yaml
    '';
    # cp ${upfConfig.upf.generated} $out/upf.yaml
    # cp ${udrConfig.udr.generated} $out/udr.yaml
  };
}
