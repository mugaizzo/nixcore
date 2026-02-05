# Open5GS Configuration Documentation

A comprehensive Nix-based configuration system for Open5GS 5G Core components with 
interactive documentation and search.

## Features

- 🎯 **Type-safe**: All configuration options are strongly typed
- 📚 **Well-documented**: Every option includes descriptions, types, and examples
- 🔍 **Multi-component Search**: Search across SMF, UPF, and future components
- 🔧 **Flexible**: Easy to override defaults
- ✅ **Validated**: Configuration validated at build time
- 🌐 **Beautiful Docs**: Interactive documentation website

- **Hierarchical organization**: Clear separation between 4G, 5G, and common NFs
- **Flexible enablement**: Enable entire generations or individual NFs
- **Smart defaults**: When enabling 4G/5G, all relevant NFs are enabled by default
- **Granular control**: Can still disable specific NFs even when the generation is enabled
- **Backward compatibility**: Existing configurations still work with individual NF configs

## Supported Components

- **SMF** (Session Management Function) - Session management and UE IP allocation
- **UPF** (User Plane Function) - User plane packet processing
- More components coming soon!

## Quick Start

View the full documentation at: https://mugaizzo.github.io/open5gs-config-docs

**Search all options**: https://mugaizzo.github.io/open5gs-config-docs/search/

```nix
{
  inputs.open5gs-config.url = "github:mugaizzo/open5gs-config-docs";
  
  outputs = { self, nixpkgs, open5gs-config }: {
    # Use in your configuration
  };
}
```

## Usage Example

```nix
{ pkgs, open5gs-config, ... }:

let
  smfConfig = (pkgs.lib.evalModules {
    modules = [
      open5gs-config.lib.mkSMFConfig
      {
        smf = {
          global.max.ue = 2048;
          logger.level = "info";
          pfcp.client.upf.address = "192.168.100.7";
        };
      }
    ];
  }).config.smf.generated;

  upfConfig = (pkgs.lib.evalModules {
    modules = [
      open5gs-config.lib.mkUPFConfig
      {
        upf = {
          global.max.ue = 2048;
          logger.level = "info";
          session = [
            {
              subnet = "10.45.0.0/16";
              gateway = "10.45.0.1";
              dnn = "internet";
            }
          ];
        };
      }
    ];
  }).config.upf.generated;
in
{
  # Use smfConfig and upfConfig in your system
}
```

## Local Development

```bash
# Build documentation with search
nix build .#docs

# Serve locally
nix run .#serve
# Visit:
#   http://localhost:8000         - Main documentation
#   http://localhost:8000/search/ - Multi-component search
```

## Documentation Structure

- **Getting Started Guide**: Learn the basics
- **Options Reference**: 
  - SMF options with descriptions
  - UPF options with descriptions
- **🔍 Interactive Search**: Search across all components
- **Examples**: Production-ready configurations

## Search Features

The integrated multi-component search provides:
- ⚡ **Instant results** - Client-side search, no server needed
- 🎯 **Component filtering** - Search within SMF, UPF, or all components
- 📍 **Direct links** - Jump to GitHub source or documentation
- 🏷️ **Rich metadata** - See types, defaults, and examples

## Contributing

Contributions welcome! To add a new component:

1. Create `modules/COMPONENT-config.nix`
2. Add to `docs/default.nix` in the `scopes` array
3. Update documentation

## License

MIT License
