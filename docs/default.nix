{
  pkgs,
  system,
  smfModule,
  upfModule,
  udrModule,
  udmModule,
  ausfModule,
  bsfModule,
  hssModule,
  nrfModule,
  amfModule,
  nssfModule,
  pcfModule,
  pcrfModule,
  scpModule,
  sepp1Module,
  sepp2Module,
  mmeModule,
  sgwcModule,
  sgwuModule,
  mkNuschtosSearch,
  mkMultiSearch,
}: let
  inherit (pkgs) lib;

  rootPath = toString ./..;

  # Helper to evaluate a module and generate docs
  mkModuleDocs = {
    module,
    prefix,
  }: let
    moduleEval = lib.evalModules {
      modules = [
        module
        {
          _module.args = {
            inherit pkgs;
            config = {};
          };
          _module.check = false;
        }
      ];
    };

    transformOptions = opt:
      opt
      // {
        declarations =
          map (
            decl:
              if lib.hasPrefix rootPath (toString decl)
              then {
                url = "https://github.com/mugaizzo/open5gs-config-docs/blob/main/${lib.removePrefix "/" (lib.removePrefix rootPath (toString decl))}";
                name = "<open5gs-config/${lib.removePrefix "/" (lib.removePrefix rootPath (toString decl))}>";
              }
              else decl
          )
          opt.declarations;
      };

    options = moduleEval.options.${prefix};

    options-json =
      (pkgs.nixosOptionsDoc {
        inherit options transformOptions;
      }).optionsJSON;

    options-md =
      (pkgs.nixosOptionsDoc {
        inherit options transformOptions;
      }).optionsCommonMark;
  in {
    inherit options-json options-md;
  };

  # Generate docs for all modules
  smfDocs = mkModuleDocs {
    module = smfModule;
    prefix = "smf";
  };
  upfDocs = mkModuleDocs {
    module = upfModule;
    prefix = "upf";
  };
  udrDocs = mkModuleDocs {
    module = udrModule;
    prefix = "udr";
  };
  udmDocs = mkModuleDocs {
    module = udmModule;
    prefix = "udm";
  };
  ausfDocs = mkModuleDocs {
    module = ausfModule;
    prefix = "ausf";
  };
  bsfDocs = mkModuleDocs {
    module = bsfModule;
    prefix = "bsf";
  };
  hssDocs = mkModuleDocs {
    module = hssModule;
    prefix = "hss";
  };
  nrfDocs = mkModuleDocs {
    module = nrfModule;
    prefix = "nrf";
  };
  amfDocs = mkModuleDocs {
    module = amfModule;
    prefix = "amf";
  };
  nssfDocs = mkModuleDocs {
    module = nssfModule;
    prefix = "nssf";
  };
  pcfDocs = mkModuleDocs {
    module = pcfModule;
    prefix = "pcf";
  };
  pcrfDocs = mkModuleDocs {
    module = pcrfModule;
    prefix = "pcrf";
  };
  scpDocs = mkModuleDocs {
    module = scpModule;
    prefix = "scp";
  };
  sepp1Docs = mkModuleDocs {
    module = sepp1Module;
    prefix = "sepp1";
  };
  sepp2Docs = mkModuleDocs {
    module = sepp2Module;
    prefix = "sepp2";
  };
  mmeDocs = mkModuleDocs {
    module = mmeModule;
    prefix = "mme";
  };
  sgwcDocs = mkModuleDocs {
    module = sgwcModule;
    prefix = "sgwc";
  };
  sgwuDocs = mkModuleDocs {
    module = sgwuModule;
    prefix = "sgwu";
  };
in
  lib.fix (self: {
    # Individual module outputs
    smf-options-json = smfDocs.options-json;
    smf-options-md = smfDocs.options-md;

    upf-options-json = upfDocs.options-json;
    upf-options-md = upfDocs.options-md;

    udr-options-json = udrDocs.options-json;
    udr-options-md = udrDocs.options-md;

    # Multi-scope search
    search = mkMultiSearch {
      title = "NixCore Configuration Options Search";
      baseHref = "/search/";
      scopes = [
        {
          name = "SMF Options";
          optionsJSON = smfDocs.options-json + "/share/doc/nixos/options.json";
          urlPrefix = "https://github.com/mugaizzo/open5gs-config-docs/tree/main";
        }
        {
          name = "UPF Options";
          optionsJSON = upfDocs.options-json + "/share/doc/nixos/options.json";
          urlPrefix = "https://github.com/mugaizzo/open5gs-config-docs/tree/main";
        }
        {
          name = "UDR Options";
          optionsJSON = udrDocs.options-json + "/share/doc/nixos/options.json";
          urlPrefix = "https://github.com/mugaizzo/open5gs-config-docs/tree/main";
        }
        {
          name = "UDM Options";
          optionsJSON = udmDocs.options-json + "/share/doc/nixos/options.json";
          urlPrefix = "https://github.com/mugaizzo/open5gs-config-docs/tree/main";
        }
        {
          name = "AUSF Options";
          optionsJSON = ausfDocs.options-json + "/share/doc/nixos/options.json";
          urlPrefix = "https://github.com/mugaizzo/open5gs-config-docs/tree/main";
        }
        {
          name = "BSF Options";
          optionsJSON = bsfDocs.options-json + "/share/doc/nixos/options.json";
          urlPrefix = "https://github.com/mugaizzo/open5gs-config-docs/tree/main";
        }
        {
          name = "HSS Options";
          optionsJSON = hssDocs.options-json + "/share/doc/nixos/options.json";
          urlPrefix = "https://github.com/mugaizzo/open5gs-config-docs/tree/main";
        }
        {
          name = "NRF Options";
          optionsJSON = nrfDocs.options-json + "/share/doc/nixos/options.json";
          urlPrefix = "https://github.com/mugaizzo/open5gs-config-docs/tree/main";
        }
        {
          name = "AMF Options";
          optionsJSON = amfDocs.options-json + "/share/doc/nixos/options.json";
          urlPrefix = "https://github.com/mugaizzo/open5gs-config-docs/tree/main";
        }
        {
          name = "NSSF Options";
          optionsJSON = nssfDocs.options-json + "/share/doc/nixos/options.json";
          urlPrefix = "https://github.com/mugaizzo/open5gs-config-docs/tree/main";
        }
        {
          name = "PCF Options";
          optionsJSON = pcfDocs.options-json + "/share/doc/nixos/options.json";
          urlPrefix = "https://github.com/mugaizzo/open5gs-config-docs/tree/main";
        }
        {
          name = "PCRF Options";
          optionsJSON = pcrfDocs.options-json + "/share/doc/nixos/options.json";
          urlPrefix = "https://github.com/mugaizzo/open5gs-config-docs/tree/main";
        }
        {
          name = "SCP Options";
          optionsJSON = scpDocs.options-json + "/share/doc/nixos/options.json";
          urlPrefix = "https://github.com/mugaizzo/open5gs-config-docs/tree/main";
        }
        {
          name = "SEPP1 Options";
          optionsJSON = sepp1Docs.options-json + "/share/doc/nixos/options.json";
          urlPrefix = "https://github.com/mugaizzo/open5gs-config-docs/tree/main";
        }
        {
          name = "SEPP2 Options";
          optionsJSON = sepp2Docs.options-json + "/share/doc/nixos/options.json";
          urlPrefix = "https://github.com/mugaizzo/open5gs-config-docs/tree/main";
        }
        {
          name = "MME Options";
          optionsJSON = mmeDocs.options-json + "/share/doc/nixos/options.json";
          urlPrefix = "https://github.com/mugaizzo/open5gs-config-docs/tree/main";
        }
        {
          name = "SGWC Options";
          optionsJSON = sgwcDocs.options-json + "/share/doc/nixos/options.json";
          urlPrefix = "https://github.com/mugaizzo/open5gs-config-docs/tree/main";
        }
        {
          name = "SGWU Options";
          optionsJSON = sgwuDocs.options-json + "/share/doc/nixos/options.json";
          urlPrefix = "https://github.com/mugaizzo/open5gs-config-docs/tree/main";
        }
      ];
    };

    # Build the mdBook documentation
    docs = pkgs.stdenv.mkDerivation {
      name = "open5gs-config-docs";

      src = lib.fileset.toSource {
        root = ./.;
        fileset = lib.fileset.unions [
          ./mdbook
          ./user-guide
        ];
      };

      nativeBuildInputs = [pkgs.mdbook];

      buildPhase = ''
        mkdir -p $out

        # Copy source files
        cp -r $src/mdbook/* ./
        mkdir -p ./user-guide
        cp -r $src/user-guide/* ./user-guide/ || true

        # Generate options documentation
        mkdir -p ./options/smf
        mkdir -p ./options/upf
        mkdir -p ./options/udr
        mkdir -p ./options/udm
        mkdir -p ./options/ausf
        mkdir -p ./options/bsf
        mkdir -p ./options/hss
        mkdir -p ./options/nrf
        mkdir -p ./options/amf
        mkdir -p ./options/nssf
        mkdir -p ./options/pcf
        mkdir -p ./options/pcrf
        mkdir -p ./options/scp
        mkdir -p ./options/sepp1
        mkdir -p ./options/sepp2
        mkdir -p ./options/mme
        mkdir -p ./options/sgwc
        mkdir -p ./options/sgwu

        cp ${smfDocs.options-md} ./options/smf/index.md
        cp ${upfDocs.options-md} ./options/upf/index.md
        cp ${udrDocs.options-md} ./options/udr/index.md
        cp ${udmDocs.options-md} ./options/udm/index.md
        cp ${ausfDocs.options-md} ./options/ausf/index.md
        cp ${bsfDocs.options-md} ./options/bsf/index.md
        cp ${hssDocs.options-md} ./options/hss/index.md
        cp ${nrfDocs.options-md} ./options/nrf/index.md
        cp ${amfDocs.options-md} ./options/amf/index.md
        cp ${nssfDocs.options-md} ./options/nssf/index.md
        cp ${pcfDocs.options-md} ./options/pcf/index.md
        cp ${pcrfDocs.options-md} ./options/pcrf/index.md
        cp ${scpDocs.options-md} ./options/scp/index.md
        cp ${sepp1Docs.options-md} ./options/sepp1/index.md
        cp ${sepp2Docs.options-md} ./options/sepp2/index.md
        cp ${mmeDocs.options-md} ./options/mme/index.md
        cp ${sgwcDocs.options-md} ./options/sgwc/index.md
        cp ${sgwuDocs.options-md} ./options/sgwu/index.md

        # Create main options index
        cat > ./options/index.md << 'EOF'
        # Configuration Options

        Browse all available configuration options for Open5GS components:

        ## Components

        - [SMF (Session Management Function)](./smf/index.md) - Configure the SMF component
        - [UPF (User Plane Function)](./upf/index.md) - Configure the UPF component
        - [UDR (Unified Data Repository)](./udr/index.md) - Configure the UDR component
        - [UDM (Unified Data Management)](./udm/index.md) - Configure the UDM component
        - [AUSF (Unified Data Management)](./ausf/index.md) - Configure the AUSF component
        - [HSS (Unified Data Management)](./hss/index.md) - Configure the HSS component
        - [NRF (Unified Data Management)](./nrf/index.md) - Configure the NRF component
        - [AMF (Unified Data Management)](./amf/index.md) - Configure the AMF component
        - [NSSF (Unified Data Management)](./nssf/index.md) - Configure the NSSF component
        - [PCF (Unified Data Management)](./pcf/index.md) - Configure the PCF
        - [PCRF (Unified Data Management)](./pcrf/index.md) - Configure the PCRF component
        - [SCP (Unified Data Management)](./scp/index.md) - Configure the SCP component
        - [SEPP1 (Unified Data Management)](./sepp1/index.md) - Configure the SEPP1 component
        - [SEPP2 (Unified Data Management)](./sepp2/index.md) - Configure the SEPP2 component
        - [MME (Unified Data Management)](./mme/index.md) - Configure the MME component
        - [SGWC (Unified Data Management)](./sgwc/index.md) - Configure the SGWC component
        - [SGWU (Unified Data Management)](./sgwu/index.md) - Configure the SGWU component

        ## Quick Search

        Use the [Options Search](../search/index.html) to quickly find specific options across all components.
        EOF

        # Build the book
        mdbook build

        # Copy output
        cp -r ./book/* $out/

        # Add search interface
        mkdir -p $out/search
        cp -r ${self.search}/* $out/search/
      '';
    };

    # Development server
    serve-docs = pkgs.writeShellScriptBin "serve-docs" ''
      echo "🚀 Starting NixCore documentation server"
      echo ""
      echo "📚 Main docs:    http://localhost:8000"
      echo "🔍 Search:       http://localhost:8000/search/"
      echo "📝 SMF Options:  http://localhost:8000/options/smf/"
      echo "📝 UPF Options:  http://localhost:8000/options/upf/"
      echo "📝 UDR Options:  http://localhost:8000/options/udr/"
      echo "📝 UDM Options:  http://localhost:8000/options/udm/"
      echo "📝 AUSF Options:  http://localhost:8000/options/ausf/"
      echo "📝 BSF Options:  http://localhost:8000/options/bsf/"
      echo "📝 HSS Options:  http://localhost:8000/options/hss/"
      echo "📝 NRF Options:  http://localhost:8000/options/nrf/"
      echo "📝 AMF Options:  http://localhost:8000/options/amf/"
      echo "📝 NSSF Options:  http://localhost:8000/options/nssf/"
      echo "📝 PCF Options:  http://localhost:8000/options/pcf/"
      echo "📝 PCRF Options:  http://localhost:8000/options/pcrf/"
      echo "📝 SCP Options:  http://localhost:8000/options/scp/"
      echo "📝 SEPP1 Options:  http://localhost:8000/options/sepp1/"
      echo "📝 SEPP2 Options:  http://localhost:8000/options/sepp2/"
      echo "📝 MME Options:  http://localhost:8000/options/mme/"
      echo "📝 SGWC Options:  http://localhost:8000/options/sgwc/"
      echo "📝 SGWU Options:  http://localhost:8000/options/sgwu/"
      echo ""
      ${pkgs.python3}/bin/python -m http.server --directory ${self.docs} 8000
    '';
  })
