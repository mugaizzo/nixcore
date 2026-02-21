{
  nixpkgs,
  pkgs,
  system,
  ogsPkg,
  modulesPath,
}: userConfig: let
  fltr = import ./filterNullsRecursive.nix {lib = nixpkgs.lib;};
  evalCfg =
    (nixpkgs.lib.evalModules {
      modules = [
        "${modulesPath}/open5gs.nix"
        {_module.args.pkgs = pkgs;}
        {_module.args.fltr = fltr;}
        userConfig
      ];
    }).config;

  userGenerated = evalCfg.open5gs.generated;

  userYaml = pkgs.runCommand "open5gs-configs" {} ''
    mkdir -p $out
    ${nixpkgs.lib.concatStringsSep "\n" (
      map
      (name: "cp ${userGenerated.${name}} $out/${name}.yaml.in")
      (builtins.attrNames userGenerated)
    )}
  '';
in
  ogsPkg.packages.${system}.default.overrideAttrs (old: {
    postPatch = ''
      ${old.postPatch or ""}
      mkdir -p configs/open5gs
      cp -r ${userYaml}/. configs/open5gs/
    '';
  })
