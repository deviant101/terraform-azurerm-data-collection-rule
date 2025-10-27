# Azure Monitor Data Collection Rule (DCR) Terraform Module

[![Terraform](https://img.shields.io/badge/Terraform-%E2%89%A5%201.0-623CE4?logo=terraform)](https://www.terraform.io/)
[![Azure](https://img.shields.io/badge/Azure-Monitor-0078D4?logo=microsoftazure)](https://azure.microsoft.com/en-us/services/monitor/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

A comprehensive Terraform module for creating and managing Azure Monitor Data Collection Rules (DCRs) with support for multiple data sources, destinations, and automatic Azure Monitor Agent (AMA) installation.

## Features

- ✅ **Complete Data Source Support**: Performance counters, Windows Event Logs, Syslog, IIS logs, custom log files, and extensions
- 🎯 **Multiple Destinations**: Log Analytics, Azure Monitor Metrics, Event Hub, and Storage Blob
- 🔄 **Data Flow Transformations**: Support for KQL transformations and custom output streams
- 🤖 **Automatic AMA Installation**: Deploys Azure Monitor Agent (Linux/Windows) to target VMs
- 📊 **Custom Stream Declarations**: Define custom log schemas for specialized data collection
- 🔐 **Managed Identity Support**: System-assigned and user-assigned identity options
- 🏷️ **Resource Associations**: Automatically associate DCRs with VMs and VM Scale Sets
- 🚀 **Production Ready**: Follows Terraform and Azure best practices
- 📦 **Flexible Configuration**: Dynamic blocks for optional configurations

## Table of Contents

- [Usage](#usage)
- [Requirements](#requirements)
- [Inputs](#inputs)
- [Outputs](#outputs)
- [Data Source Types](#data-source-types)
- [Destination Types](#destination-types)
- [Data Flows](#data-flows)
- [Common Use Cases](#common-use-cases)
- [Azure Monitor Agent](#azure-monitor-agent)
- [Notes](#notes)
- [Examples](#examples)
- [Contributing](#contributing)
- [License](#license)

## Usage

Basic example for Windows VM monitoring:

```hcl
module "windows_dcr" {
  source = "github.com/deviant101/terraform-azurerm-data-collection-rule"

  name                = "windows-vm-monitoring"
  resource_group_name = "monitoring-rg"
  location            = "eastus"
  kind                = "Windows"
  description         = "Collect performance counters and event logs from Windows VMs"

  # Performance counters
  performance_counters = [
    {
      name                          = "perfCounterDataSource"
      streams                       = ["Microsoft-Perf", "Microsoft-InsightsMetrics"]
      sampling_frequency_in_seconds = 60
      counter_specifiers = [
        "\\Processor(_Total)\\% Processor Time",
        "\\Memory\\Available Bytes",
        "\\LogicalDisk(_Total)\\% Free Space"
      ]
    }
  ]

  # Windows Event Logs
  windows_event_logs = [
    {
      name    = "eventLogDataSource"
      streams = ["Microsoft-Event"]
      x_path_queries = [
        "Application!*[System[(Level=1 or Level=2 or Level=3)]]",
        "System!*[System[(Level=1 or Level=2 or Level=3)]]"
      ]
    }
  ]

  # Log Analytics destination
  log_analytics_destinations = [
    {
      name                  = "logAnalyticsDestination"
      workspace_resource_id = azurerm_log_analytics_workspace.example.id
    }
  ]

  # Data flows
  data_flows = [
    {
      streams      = ["Microsoft-Perf", "Microsoft-InsightsMetrics"]
      destinations = ["logAnalyticsDestination"]
    },
    {
      streams      = ["Microsoft-Event"]
      destinations = ["logAnalyticsDestination"]
    }
  ]

  # Associate with VMs
  target_resource_ids = [
    azurerm_windows_virtual_machine.vm1.id,
    azurerm_windows_virtual_machine.vm2.id
  ]

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
```

📚 **For detailed examples and use cases, see [USAGE.md](USAGE.md)**

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |

## Inputs

This module supports comprehensive configuration for data collection rules with multiple data sources and destinations.

**Required Inputs:**
- `name` - The name of the Data Collection Rule
- `resource_group_name` - The resource group name
- `location` - Azure region for the DCR

**Core Configuration:**
- `description` - Description of the DCR (default: `""`)
- `kind` - Kind of DCR: `null` (both), `"Linux"`, or `"Windows"` (default: `null`)
- `data_collection_endpoint_id` - Optional DCE ID for private endpoints

**Data Sources:**
- `performance_counters` - Windows/Linux performance counter collection
- `windows_event_logs` - Windows Event Log collection
- `syslog` - Linux Syslog collection
- `iis_logs` - IIS web server log collection
- `log_files` - Custom log file collection
- `extensions` - Custom data source extensions

**Destinations:**
- `log_analytics_destinations` - Log Analytics workspace destinations
- `enable_azure_monitor_metrics` - Enable Azure Monitor Metrics (default: `false`)
- `event_hub_destinations` - Event Hub streaming destinations
- `storage_blob_destinations` - Storage account blob destinations

**Data Processing:**
- `data_flows` - Define data routing and transformations
- `stream_declarations` - Custom log stream schemas

**Identity & Associations:**
- `identity_type` - Managed identity type (`null`, `"SystemAssigned"`, `"UserAssigned"`)
- `identity_ids` - User-assigned identity IDs
- `target_resource_ids` - VMs/VMSS to associate with this DCR

**Metadata:**
- `tags` - Resource tags

📋 **For complete input specifications and types, see [USAGE.md](USAGE.md#module-inputs-reference)**

## Outputs

| Name | Description |
|------|-------------|
| id | The ID of the Data Collection Rule |
| name | The name of the Data Collection Rule |
| immutable_id | The immutable ID of the DCR (used in ARM templates) |
| location | The location of the Data Collection Rule |
| resource_group_name | The resource group name |
| association_ids | Map of target resource IDs to their DCR association IDs |

## Data Source Types

### Performance Counters

Collect performance metrics from Windows and Linux systems.

**Common Windows Counters:**
- `\\Processor(_Total)\\% Processor Time`
- `\\Memory\\Available Bytes`
- `\\LogicalDisk(_Total)\\% Free Space`
- `\\Network Interface(*)\\Bytes Total/sec`

**Common Linux Counters:**
- `Processor(*)\\% Processor Time`
- `Memory(*)\\Available MBytes`
- `Logical Disk(*)\\% Free Space`

**Streams:**
- `Microsoft-Perf` - Standard performance data
- `Microsoft-InsightsMetrics` - Azure Monitor metrics

### Windows Event Logs

Collect Windows Event Logs using XPath queries.

**Common XPath Queries:**
- Application errors: `Application!*[System[(Level=1 or Level=2 or Level=3)]]`
- System errors: `System!*[System[(Level=1 or Level=2 or Level=3)]]`
- Security audits: `Security!*[System[(EventID=4624 or EventID=4625)]]`

**Streams:**
- `Microsoft-Event` - Windows Event Logs
- `Microsoft-WindowsEvent` - Structured Windows events

### Syslog

Collect Linux system logs by facility and severity.

**Facilities:**
- `auth`, `authpriv`, `cron`, `daemon`, `kern`, `syslog`, `user`

**Log Levels:**
- `Debug`, `Info`, `Notice`, `Warning`, `Error`, `Critical`, `Alert`, `Emergency`

**Streams:**
- `Microsoft-Syslog` - Linux Syslog data

### IIS Logs

Collect IIS web server logs.

**Streams:**
- `Microsoft-W3CIISLog` - IIS W3C format logs

### Log Files

Collect custom application logs with pattern matching.

**Supported Formats:**
- `text` - Plain text logs with custom parsing

### Extensions

Use custom data collection extensions for specialized scenarios.

## Destination Types

### Log Analytics Workspace

Send data to Azure Log Analytics for querying and analysis.

```hcl
log_analytics_destinations = [
  {
    name                  = "workspace1"
    workspace_resource_id = azurerm_log_analytics_workspace.example.id
  }
]
```

### Azure Monitor Metrics

Send performance data to Azure Monitor Metrics for near real-time alerting.

```hcl
enable_azure_monitor_metrics = true
azure_monitor_metrics_name   = "azureMonitorMetrics-default"
```

### Event Hub

Stream data to Event Hubs for real-time processing or SIEM integration.

```hcl
event_hub_destinations = [
  {
    name         = "securityEvents"
    event_hub_id = azurerm_eventhub.security.id
  }
]
```

### Storage Blob

Archive data to Azure Storage for long-term retention.

```hcl
storage_blob_destinations = [
  {
    name               = "archiveStorage"
    storage_account_id = azurerm_storage_account.archive.id
    container_name     = "logs"
  }
]
```

## Data Flows

Data flows define how collected data is routed to destinations and optionally transformed.

### Basic Data Flow

```hcl
data_flows = [
  {
    streams      = ["Microsoft-Perf", "Microsoft-Event"]
    destinations = ["logAnalyticsDestination"]
  }
]
```

### Data Flow with KQL Transformation

```hcl
data_flows = [
  {
    streams       = ["Microsoft-Perf"]
    destinations  = ["logAnalyticsDestination"]
    transform_kql = "source | where ObjectName == 'Processor' | extend ComputerName = Computer"
    output_stream = "Microsoft-Perf"
  }
]
```

### Multiple Destinations

```hcl
data_flows = [
  {
    streams      = ["Microsoft-Syslog"]
    destinations = ["logAnalyticsDestination", "eventHubDestination"]
  }
]
```

## Common Use Cases

1. **Infrastructure Monitoring**: Collect performance metrics and system events from VMs
2. **Application Logging**: Gather custom application logs using log file data sources
3. **Security Monitoring**: Collect security events and forward to SIEM via Event Hub
4. **Compliance**: Archive logs to Storage for regulatory requirements
5. **Custom Metrics**: Transform performance data and send to Azure Monitor Metrics
6. **Multi-Destination**: Send critical data to multiple destinations for redundancy

## Azure Monitor Agent

This module automatically installs the Azure Monitor Agent (AMA) on target VMs based on the `kind` parameter:

- **Windows VMs**: Installs `AzureMonitorWindowsAgent` (version 1.18+)
- **Linux VMs**: Installs `AzureMonitorLinuxAgent` (version 1.28+)

### Agent Features

- ✅ Auto-upgrade to latest minor versions
- ✅ Automatic upgrade enabled for major versions
- ✅ Managed by Azure platform
- ✅ No manual configuration required

### Prerequisites

- VMs must have outbound connectivity to Azure
- For private network scenarios, use a Data Collection Endpoint (DCE)
- VMs must have a managed identity if using authentication

## Notes

### Data Collection Endpoints (DCE)

Use DCEs when:
- VMs are on private networks without direct internet access
- You need to control egress through specific endpoints
- Implementing network isolation requirements

```hcl
data_collection_endpoint_id = azurerm_monitor_data_collection_endpoint.example.id
```

### Stream Declarations

Required for custom log collection:

```hcl
stream_declarations = [
  {
    stream_name = "Custom-MyApp-Logs"
    columns = [
      { name = "TimeGenerated", type = "datetime" },
      { name = "Message", type = "string" },
      { name = "Level", type = "string" }
    ]
  }
]
```

### Performance Considerations

- **Sampling Frequency**: Balance between data granularity and cost (typical: 60 seconds)
- **Counter Selection**: Only collect necessary counters to minimize data ingestion
- **Data Transformation**: Use KQL transforms to filter and reduce data volume
- **Multiple DCRs**: Create separate DCRs for different workload types

### Costs

DCR costs include:
- **Data Ingestion**: Charged per GB ingested to Log Analytics
- **Data Retention**: Storage costs for retained data
- **Agent Operation**: No direct cost for AMA, but generates data
- **Transformation**: Additional processing for KQL transforms

### Limitations

- **DCR Count**: Maximum 100 DCRs per subscription per region
- **Associations**: Maximum 100 associations per DCR
- **Counters**: Maximum 100 performance counter specifiers per DCR
- **XPath Queries**: Maximum 20 XPath queries per Windows Event Log data source

### Troubleshooting

**Agent Not Collecting Data:**
1. Verify AMA extension is installed: `az vm extension list`
2. Check DCR association: `az monitor data-collection rule association list`
3. Review agent logs on VM: `/var/opt/microsoft/azuremonitoragent/log/` (Linux) or `C:\WindowsAzure\Logs\Plugins\` (Windows)

**Data Not Appearing in Log Analytics:**
1. Verify data flow configuration matches source streams
2. Check destination workspace ID is correct
3. Allow 5-10 minutes for initial data to appear
4. Query using correct table names (e.g., `Perf`, `Event`, `Syslog`)

## Examples

See [USAGE.md](USAGE.md) for comprehensive examples including:

- Windows VM monitoring with performance counters and event logs
- Linux server monitoring with Syslog and performance metrics
- IIS web server log collection
- Custom application log collection
- Multi-destination data flows
- Data transformation with KQL
- Security event collection
- Container monitoring
- VM Scale Set monitoring
- Multi-environment deployments

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This module is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Author

Created and maintained by [Farrukh Riaz](https://github.com/deviant101)

## Support

For issues and questions:

- 🐛 [Open an issue](https://github.com/deviant101/terraform-azurerm-data-collection-rule/issues)
- 📧 Contact: thefarrukhriaz@gmail.com
- 📚 [Azure Monitor DCR Documentation](https://learn.microsoft.com/en-us/azure/azure-monitor/essentials/data-collection-rule-overview)

## Related Resources

- [Azure Monitor Overview](https://learn.microsoft.com/en-us/azure/azure-monitor/overview)
- [Data Collection Rules](https://learn.microsoft.com/en-us/azure/azure-monitor/essentials/data-collection-rule-overview)
- [Azure Monitor Agent](https://learn.microsoft.com/en-us/azure/azure-monitor/agents/azure-monitor-agent-overview)
- [Log Analytics Workspace](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/log-analytics-workspace-overview)
- [Terraform AzureRM Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)

---

**⭐ If you find this module useful, please consider giving it a star on GitHub!**
