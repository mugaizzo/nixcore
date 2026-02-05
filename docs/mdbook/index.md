# Open5GS Configuration Documentation

Welcome to the Open5GS Configuration Documentation.

This documentation covers configuration options for Open5GS 5G core network components,
managed through Nix modules with full type safety and validation.

## Quick Links

- [Getting Started](./getting-started.md) - Learn how to use this configuration system
- [All Options](./options/index.md) - Browse all configuration options
  - [SMF Options](./options/smf/index.md) - Session Management Function
  - [UPF Options](./options/upf/index.md) - User Plane Function
  - [UDR Options](./options/udr/index.md) - Unified Data Repository
  - [UDM Options](./options/udm/index.md) - Unified Data Management
  - [AUSF Options](./options/ausf/index.md) - Unified Data Management
  - [BSF Options](./options/bsf/index.md) - Unified Data Management
  - [HSS Options](./options/hss/index.md) - Unified Data Management
  - [NRF Options](./options/nrf/index.md) - Unified Data Management
  - [AMF Options](./options/amf/index.md) - Unified Data Management
  - [NSSF Options](./options/nssf/index.md) - Unified Data Management
  - [PCF Options](./options/pcf/index.md) - Unified Data Management
  - [PCRF Options](./options/pcrf/index.md) - Unified Data Management
  - [SCP Options](./options/scp/index.md) - Unified Data Management
  - [SEPP1 Options](./options/sepp1/index.md) - Unified Data Management
  - [SEPP2 Options](./options/sepp2/index.md) - Unified Data Management
  - [MME Options](./options/mme/index.md) - Unified Data Management
  - [SGWC Options](./options/sgwc/index.md) - Unified Data Management
  - [SGWU Options](./options/sgwu/index.md) - Unified Data Management
- [Examples](./user-guide/examples.md) - Real-world configuration examples
- [Search Options](./search/index.html) - Fast search across all components

## Supported Components

### SMF (Session Management Function)

Manages UE sessions and handles session-related functions including:

- IP address allocation for UE
- Selection and control of User Plane Functions (UPF)
- PDU session establishment, modification, and release
- Policy enforcement

[📖 View SMF Options](./options/smf/index.md)

### UPF (User Plane Function)

Handles user plane packet processing and forwarding:

- Packet inspection and filtering
- Traffic steering and routing
- QoS enforcement
- Usage reporting

[📖 View UPF Options](./options/upf/index.md)

### UDR (Unified Data Repository)

[📖 View UDR Options](./options/udr/index.md)

### UDR (Unified Data Management)

[📖 View UDM Options](./options/udm/index.md)

### AUSF (Authentication Function)

[📖 View AUSF Options](./options/AUSF/index.md)

### BSF (Binding Support Function)

[📖 View BSF Options](./options/bsf/index.md)

### HSS (Home Subscriber Service)

[📖 View HSS Options](./options/hss/index.md)

### NRF (Home Subscriber Service)

[📖 View NRF Options](./options/nrf/index.md)

### AMF (Home Subscriber Service)

[📖 View AMF Options](./options/amf/index.md)

### NSSF (Home Subscriber Service)

[📖 View NSSF Options](./options/nssf/index.md)

### PCF (Home Subscriber Service)

[📖 View PCF Options](./options/pcf/index.md)

### PCRF (Home Subscriber Service)

[📖 View PCRF Options](./options/pcrf/index.md)

### SCP (Home Subscriber Service)

[📖 View SCP Options](./options/scp/index.md)

### SEPP1 (Home Subscriber Service)

[📖 View SEPP1 Options](./options/sepp1/index.md)

### SEPP2 (Home Subscriber Service)

[📖 View SEPP2 Options](./options/sepp2/index.md)

### MME (Home Subscriber Service)

[📖 View MME Options](./options/mme/index.md)

### SGWC (Home Subscriber Service)

[📖 View SGWC Options](./options/sgwc/index.md)

### SGWU (Home Subscriber Service)

[📖 View SGWU Options](./options/sgwu/index.md)

## Features

- 🎯 **Type-safe**: All options are strongly typed using NixOS module system
- 📚 **Well-documented**: Every option includes detailed descriptions and examples
- 🔍 **Searchable**: Fast search across all components
- 🔧 **Flexible**: Easy to override defaults
- ✅ **Validated**: Configuration is validated at build time
- 🔗 **Integrated**: SMF and UPF configurations work together seamlessly

## What is Open5GS?

Open5GS is an open-source implementation of 5G Core and EPC (Evolved Packet Core).
This documentation focuses on declarative, type-safe configuration using Nix.
