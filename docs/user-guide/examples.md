# Configuration Examples

## Complete 5G Core Setup

### SMF + UPF Configuration

````nix
{
  # SMF Configuration
  smf = {
    global.max.ue = 2048;

    sbi.server.address = "smf.5gc.mnc001.mcc001.3gppnetwork.org";
    sbi.client.scp.uri = "http://scp.5gc.mnc001.mcc001.3gppnetwork.org:7777";
    sbi.client.sepp1.uri = "http://sepp1.5gc.mnc001.mcc001.3gppnetwork.org:7777";
    sbi.client.sepp2.uri = "http://sepp2.5gc.mnc001.mcc001.3gppnetwork.org:7777";
    sbi.client.mme.uri = "http://mme.5gc.mnc001.mcc001.3gppnetwork.org:7777";
    sbi.client.sgwc.uri = "http://sgwc.5gc.mnc001.mcc001.3gppnetwork.org:7777";
    sbi.client.sgwu.uri = "http://sgwu.5gc.mnc001.mcc001.3gppnetwork.org:7777";

    pfcp.server.address = "192.168.100.4";
    pfcp.client.upf.address = "192.168.100.7";

    session = [
      {
        subnet = "10.60.0.0/16";
        gateway = "10.60.0.1";
      }
    ];

    dns = [ "192.168.100.53" ];
  };

  # UPF Configuration
  upf = {
    global.max.ue = 2048;
    pfcp.server = [
      { address = "192.168.100.7"; }
    ];
    gtpu.server = [
      {
        address = "192.168.100.7";
        advertise = "upf1.5gc.mnc001.mcc001.3gppnetwork.org";
      }
    ];

    session = [
      {
        subnet = "10.60.0.0/16";
        gateway = "10.60.0.1";
        dnn = "internet";
      }
    ];
  };
}
```

## Multi-DNN Deployment

### Separate Internet and IMS Traffic

```nix
{
  upf = {
    session = [
      # Internet traffic
      {
        subnet = "10.45.0.0/16";
        gateway = "10.45.0.1";
        dnn = "internet";
        dev = "ogstun";
      }
      {
        subnet = "2001:db8:cafe::/48";
        gateway = "2001:db8:cafe::1";
        dnn = "internet";
        dev = "ogstun2";
      }

      # IMS traffic
      {
        subnet = "10.46.0.0/16";
        gateway = "10.46.0.1";
        dnn = "ims";
        dev = "ogstun3";
      }
      {
        subnet = "2001:db8:babe::/48";
        gateway = "2001:db8:babe::1";
        dnn = "ims";
        dev = "ogstun3";
      }
    ];

    gtpu.server = [
      {
        address = [ "192.168.100.7" "::1" ];
        teid_range_indication = 4;
        teid_range = 10;
        network_instance = "internet";
        source_interface = 0;
      }
      {
        address = "192.168.100.8";
        teid_range_indication = 4;
        teid_range = 5;
        network_instance = "ims";
        source_interface = 1;
      }
    ];
  };


  core = "open5gs"; # possible "open5gs", "oai", "free5gs"
  deployment = "binary"; # possible "binary", "containers", "containers", "k8s", "charts" 
  smf = {
    session = [
      {
        subnet = "10.45.0.0/16";
        gateway = "10.45.0.1";
      }
      {
        subnet = "10.46.0.0/16";
        gateway = "10.46.0.1";
      }
    ];
  };
}
```

## Kubernetes Deployment

### With Service Advertising

```nix
{
  upf = {
    pfcp.server = [
      {
        dev = "eth0";
        advertise = "open5gs-upf.default.svc.cluster.local";
      }
    ];

    gtpu.server = [
      {
        dev = "eth0";
        advertise = "upf.5gc.example.com";
      }
    ];
  };

  smf = {
    sbi.server.address = "smf.5gc.example.com";
    pfcp.client.upf.address = "open5gs-upf.default.svc.cluster.local";
  };
}
```

## Development Setup

### Local Testing Configuration

```nix
{
  smf = {
    global.max.ue = 10;
    logger.level = "debug";

    # Use localhost (defaults)
    # No need to override addresses
  };

  upf = {
    global.max.ue = 10;
    logger.level = "debug";

    # Simple session config
    session = [
      {
        subnet = "10.45.0.0/24";
        gateway = "10.45.0.1";
      }
    ];
  };
}
```

## Complete NixOS System Configuration

```nix
{ config, pkgs, open5gs-config, ... }:

let
  smfConfig = (pkgs.lib.evalModules {
    modules = [
      open5gs-config.lib.mkSMFConfig
      {
        smf = {
          global.max.ue = 2048;
          logger = {
            level = "info";
            file.path = "/var/log/open5gs/smf.log";
          };
          # ... your SMF options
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
          logger = {
            level = "info";
            file.path = "/var/log/open5gs/upf.log";
          };
          # ... your UPF options
        };
      }
    ];
  }).config.upf.generated;
in
{
  # SMF Service
  systemd.services.open5gs-smf = {
    description = "Open5GS SMF";
    after = [ "network.target" ];
    wantedBy = [ "multi-user.target" ];

    serviceConfig = {
      ExecStart = "${pkgs.open5gs}/bin/open5gs-smfd -c ${smfConfig}";
      Restart = "always";
    };
  };

  # UPF Service
  systemd.services.open5gs-upf = {
    description = "Open5GS UPF";
    after = [ "network.target" ];
    wantedBy = [ "multi-user.target" ];

    serviceConfig = {
      ExecStart = "${pkgs.open5gs}/bin/open5gs-upfd -c ${upfConfig}";
      Restart = "always";
    };
  };

  # Create log directory
  systemd.tmpfiles.rules = [
    "d /var/log/open5gs 0755 root root -"
  ];

  # Configure network interfaces
  networking.interfaces = {
    ogstun = {
      virtual = true;
      ipv4.addresses = [{
        address = "10.45.0.1";
        prefixLength = 16;
      }];
    };
  };
}
```
````
