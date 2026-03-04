# NixCore Configuration Documentation

Welcome to the NixCore Configuration Documentation.

This documentation covers configuration options for all open source 5G core network components (currently Open5gs, the rest is WIP), managed through Nix modules with full type safety and validation.

You can now use [Flake Builder](./coreBuilder/index.html) to build your own core.

## Quick Links

- [Getting Started](./getting-started.md) - Learn how to use this configuration system
- [Examples](./user-guide/examples.md) - Real-world configuration examples
- [Search Options](./search/index.html) - Fast search across all components
- [All Options](./options/index.md) - Browse all configuration options
  - 5G Network Functions:
    - [SMF Options](./options/5g/smf/index.md) - Session Management Function
    - [UPF Options](./options/5g/upf/index.md) - User Plane Function
    - [UDR Options](./options/5g/udr/index.md) - Unified Data Repository
    - [UDM Options](./options/5g/udm/index.md) - Unified Data Management
    - [AUSF Options](./options/5g/ausf/index.md) - AUSF (Authentication Server Function)
    - [BSF Options](./options/5g/bsf/index.md) - BSF (Binding Support Function)
    - [NRF Options](./options/5g/nrf/index.md) - NRF (Network Repository Function)
    - [AMF Options](./options/5g/amf/index.md) - AMF (Access and Mobility Management Function)
    - [NSSF Options](./options/5g/nssf/index.md) - NSSF (Network Slice Selection Function)
    - [PCF Options](./options/5g/pcf/index.md) - PCF (Policy Control Function)
    - [PCRF Options](./options/5g/pcrf/index.md) - PCRF (Policy and Charging Rules Function)
    - [SCP Options](./options/5g/scp/index.md) - SCP (Service Communication Proxy)
    - [SEPP1 Options](./options/5g/sepp1/index.md) - SEPP1 (Security Edge Protection Proxy)
    - [SEPP2 Options](./options/5g/sepp2/index.md) - SEPP2 (Security Edge Protection Proxy)
  - 4G Network Functions:
    - [HSS Options](./options/4g/hss/index.md) - HSS (Home Subscriber Server)
    - [MME Options](./options/4g/mme/index.md) - MME (Mobility Management Entity)
    - [SGWC Options](./options/4g/sgwc/index.md) - SGWC (Serving Gateway Control Plane)
    - [SGWU Options](./options/4g/sgwu/index.md) - SGWU (Serving Gateway User Plane)

<!-- ## Supported Components -->
<!---->
<!-- ### SMF (Session Management Function) -->
<!---->
<!-- Manages UE sessions and handles session-related functions including: -->
<!---->
<!-- - IP address allocation for UE -->
<!-- - Selection and control of User Plane Functions (UPF) -->
<!-- - PDU session establishment, modification, and release -->
<!-- - Policy enforcement -->
<!---->
<!-- [📖 View SMF Options](./options/5g/smf/index.md) -->
<!---->
<!-- ### UPF (User Plane Function) -->
<!---->
<!-- Handles user plane packet processing and forwarding: -->
<!---->
<!-- - Packet inspection and filtering -->
<!-- - Traffic steering and routing -->
<!-- - QoS enforcement -->
<!-- - Usage reporting -->
<!---->
<!-- [📖 View UPF Options](./options/5g/upf/index.md) -->
<!---->
<!-- ### UDR (Unified Data Repository) -->
<!---->
<!-- Manages subscription data and policy data storage for the 5G core network. -->
<!---->
<!-- [📖 View UDR Options](./options/5g/udr/index.md) -->
<!---->
<!-- ### UDM (Unified Data Management) -->
<!---->
<!-- Handles user identification, authentication, and subscription management. -->
<!---->
<!-- [📖 View UDM Options](./options/5g/udm/index.md) -->
<!---->
<!-- ### AUSF (Authentication Server Function) -->
<!---->
<!-- Performs authentication for subscribers in the 5G core network. -->
<!---->
<!-- [📖 View AUSF Options](./options/5g/AUSF/index.md) -->
<!---->
<!-- ### BSF (Binding Support Function) -->
<!---->
<!-- Supports binding of application sessions to user equipment and network functions. -->
<!---->
<!-- [📖 View BSF Options](./options/5g/bsf/index.md) -->
<!---->
<!-- ### HSS (Home Subscriber Server) -->
<!---->
<!-- Stores user subscription and authentication data for 4G networks. -->
<!---->
<!-- [📖 View HSS Options](./options/4g/hss/index.md) -->
<!---->
<!-- ### NRF (Network Repository Function) -->
<!---->
<!-- Maintains a repository of available network functions and their services. -->
<!---->
<!-- [📖 View NRF Options](./options/5g/nrf/index.md) -->
<!---->
<!-- ### AMF (Access and Mobility Management Function) -->
<!---->
<!-- Handles connection and mobility management for user equipment. -->
<!---->
<!-- [📖 View AMF Options](./options/5g/amf/index.md) -->
<!---->
<!-- ### NSSF (Network Slice Selection Function) -->
<!---->
<!-- Selects network slices for user equipment and network functions. -->
<!---->
<!-- [📖 View NSSF Options](./options/5g/nssf/index.md) -->
<!---->
<!-- ### PCF (Policy Control Function) -->
<!---->
<!-- Provides policy rules to control network behavior and resource allocation. -->
<!---->
<!-- [📖 View PCF Options](./options/5g/pcf/index.md) -->
<!---->
<!-- ### PCRF (Policy and Charging Rules Function) -->
<!---->
<!-- Manages policy and charging rules for network traffic. -->
<!---->
<!-- [📖 View PCRF Options](./options/5g/pcrf/index.md) -->
<!---->
<!-- ### SCP (Service Communication Proxy) -->
<!---->
<!-- Facilitates service-based communication between network functions. -->
<!---->
<!-- [📖 View SCP Options](./options/5g/scp/index.md) -->
<!---->
<!-- ### SEPP1 (Security Edge Protection Proxy) -->
<!---->
<!-- Secures interconnect between different operator networks. -->
<!---->
<!-- [📖 View SEPP1 Options](./options/5g/sepp1/index.md) -->
<!---->
<!-- ### SEPP2 (Security Edge Protection Proxy) -->
<!---->
<!-- Secures interconnect between different operator networks. -->
<!---->
<!-- [📖 View SEPP2 Options](./options/5g/sepp2/index.md) -->
<!---->
<!-- ### MME (Mobility Management Entity) -->
<!---->
<!-- Handles mobility management and session control in 4G networks. -->
<!---->
<!-- [📖 View MME Options](./options/4g/mme/index.md) -->
<!---->
<!-- ### SGWC (Serving Gateway Control Plane) -->
<!---->
<!-- Manages control plane functions for the serving gateway in 4G networks. -->
<!---->
<!-- [📖 View SGWC Options](./options/4g/sgwc/index.md) -->
<!---->
<!-- ### SGWU (Serving Gateway User Plane) -->
<!---->
<!-- Handles user plane data forwarding for the serving gateway in 4G networks. -->
<!---->
<!-- [📖 View SGWU Options](./options/4g/sgwu/index.md) -->

## Features

- 🎯 **Type-safe**: All options are strongly typed using NixOS module system
- 📚 **Well-documented**: Every option includes detailed descriptions and examples
- 🔍 **Searchable**: Fast search across all components
- 🔧 **Flexible**: Easy to override defaults
- ✅ **Validated**: Configuration is validated at build time
- 🔗 **Integrated**: NF Configurations work together seamlessly

<!-- ## What is Open5GS? -->
<!---->
<!-- Open5GS is an open-source implementation of 5G Core and EPC (Evolved Packet Core). -->
<!-- This documentation focuses on declarative, type-safe configuration using Nix. -->
