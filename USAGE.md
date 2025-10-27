# Usage Examples

This document provides comprehensive examples for using the Azure Monitor Data Collection Rule Terraform module.

## Table of Contents

- [Module Inputs Reference](#module-inputs-reference)
- [Basic Linux VM Monitoring](#basic-linux-vm-monitoring)
- [Basic Windows VM Monitoring](#basic-windows-vm-monitoring)
- [Custom Log Collection](#custom-log-collection)
- [Multi-Destination Routing](#multi-destination-routing)
- [KQL Data Transformation](#kql-data-transformation)
- [IIS Web Server Monitoring](#iis-web-server-monitoring)
- [Security Monitoring (Syslog)](#security-monitoring-syslog)
- [Azure Monitor Metrics](#azure-monitor-metrics)
- [Managed Identity Configuration](#managed-identity-configuration)
- [Complete Production Example](#complete-production-example)
- [Multi-Environment Setup](#multi-environment-setup)
- [Best Practices](#best-practices)
- [Troubleshooting](#troubleshooting)

---

## Module Inputs Reference

Quick reference for all available inputs when using this module.

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | The name of the Data Collection Rule | `string` | n/a | yes |
| resource_group_name | The name of the resource group in which to create the DCR | `string` | n/a | yes |
| location | Azure region for the Data Collection Rule | `string` | n/a | yes |
| description | Description of the Data Collection Rule | `string` | `""` | no |
| kind | Kind of the DCR: "Linux", "Windows", or null. Controls agent installation. | `string` | `null` | no |
| data_collection_endpoint_id | ID of the Data Collection Endpoint (optional) | `string` | `null` | no |
| performance_counters | List of performance counter configurations | <pre>list(object({<br>  name                          = string<br>  streams                       = list(string)<br>  sampling_frequency_in_seconds = number<br>  counter_specifiers            = list(string)<br>}))</pre> | `[]` | no |
| windows_event_logs | List of Windows Event Log configurations | <pre>list(object({<br>  name           = string<br>  streams        = list(string)<br>  x_path_queries = list(string)<br>}))</pre> | `[]` | no |
| syslog | List of Syslog configurations for Linux | <pre>list(object({<br>  name           = string<br>  streams        = list(string)<br>  facility_names = list(string)<br>  log_levels     = list(string)<br>}))</pre> | `[]` | no |
| iis_logs | List of IIS log configurations | <pre>list(object({<br>  name            = string<br>  streams         = list(string)<br>  log_directories = optional(list(string))<br>}))</pre> | `[]` | no |
| log_files | List of custom log file configurations | <pre>list(object({<br>  name          = string<br>  streams       = list(string)<br>  file_patterns = list(string)<br>  format        = string<br>  settings = optional(object({<br>    record_start_timestamp_format = string<br>  }))<br>}))</pre> | `[]` | no |
| extensions | List of extension data sources for custom collection | <pre>list(object({<br>  name           = string<br>  streams        = list(string)<br>  extension_name = string<br>  extension_json = string<br>}))</pre> | `[]` | no |
| log_analytics_destinations | List of Log Analytics workspace destinations | <pre>list(object({<br>  name                  = string<br>  workspace_resource_id = string<br>}))</pre> | `[]` | no |
| enable_azure_monitor_metrics | Enable Azure Monitor Metrics as destination | `bool` | `false` | no |
| azure_monitor_metrics_name | Name for Azure Monitor Metrics destination | `string` | `"azureMonitorMetrics-default"` | no |
| event_hub_destinations | List of Event Hub destinations | <pre>list(object({<br>  name         = string<br>  event_hub_id = string<br>}))</pre> | `[]` | no |
| storage_blob_destinations | List of Storage Blob destinations | <pre>list(object({<br>  name               = string<br>  storage_account_id = string<br>  container_name     = string<br>}))</pre> | `[]` | no |
| data_flows | List of data flow configurations | <pre>list(object({<br>  streams       = list(string)<br>  destinations  = list(string)<br>  transform_kql = optional(string)<br>  output_stream = optional(string)<br>}))</pre> | `[]` | no |
| stream_declarations | List of custom stream declarations for custom logs | <pre>list(object({<br>  stream_name = string<br>  columns = list(object({<br>    name = string<br>    type = string<br>  }))<br>}))</pre> | `[]` | no |
| identity_type | Type of managed identity: "SystemAssigned", "UserAssigned", or null | `string` | `null` | no |
| identity_ids | List of User Assigned Identity IDs (required if identity_type is UserAssigned) | `list(string)` | `[]` | no |
| target_resource_ids | List of resource IDs to associate with this DCR (VMs, VM Scale Sets, etc.) | `list(string)` | `[]` | no |
| tags | A mapping of tags to assign to the DCR resource | `map(string)` | `{}` | no |

---

## Basic Linux VM Monitoring

Simple monitoring for Linux VMs with performance counters and syslog.

```hcl
module "dcr_linux_basic" {
  source = "github.com/deviant101/terraform-azurerm-data-collection-rule"

  name                = "dcr-linux-basic"
  resource_group_name = azurerm_resource_group.example.name
  location            = azurerm_resource_group.example.location
  kind                = "Linux"
  description         = "Basic system monitoring for Linux VMs"

  # Performance Counters
  performance_counters = [
    {
      name                          = "systemPerfCounters"
      streams                       = ["Microsoft-Perf"]
      sampling_frequency_in_seconds = 60
      counter_specifiers = [
        "Processor(*)\\% Processor Time",
        "Processor(*)\\% Idle Time",
        "Memory(*)\\Available MBytes",
        "Memory(*)\\% Used Memory",
        "Logical Disk(*)\\% Free Space",
        "Logical Disk(*)\\Free Megabytes",
        "Network(*)\\Total Bytes Transmitted",
        "Network(*)\\Total Bytes Received"
      ]
    }
  ]

  # Syslog
  syslog = [
    {
      name           = "syslogCollection"
      streams        = ["Microsoft-Syslog"]
      facility_names = ["auth", "authpriv", "cron", "daemon", "kern", "syslog"]
      log_levels     = ["Warning", "Error", "Critical", "Alert", "Emergency"]
    }
  ]

  # Log Analytics Destination
  log_analytics_destinations = [
    {
      name                  = "primaryWorkspace"
      workspace_resource_id = azurerm_log_analytics_workspace.main.id
    }
  ]

  # Data Flow
  data_flows = [
    {
      streams      = ["Microsoft-Perf", "Microsoft-Syslog"]
      destinations = ["primaryWorkspace"]
    }
  ]

  # Associate with VMs
  target_resource_ids = [
    azurerm_linux_virtual_machine.web1.id,
    azurerm_linux_virtual_machine.web2.id
  ]

  tags = {
    Environment = "Production"
    Team        = "Operations"
  }
}
```

---

## Basic Windows VM Monitoring

Comprehensive monitoring for Windows VMs with performance counters and event logs.

```hcl
module "dcr_windows_basic" {
  source = "github.com/deviant101/terraform-azurerm-data-collection-rule"

  name                = "dcr-windows-basic"
  resource_group_name = azurerm_resource_group.example.name
  location            = azurerm_resource_group.example.location
  kind                = "Windows"
  description         = "Basic system and event monitoring for Windows VMs"

  # Performance Counters
  performance_counters = [
    {
      name                          = "systemPerfCounters"
      streams                       = ["Microsoft-Perf"]
      sampling_frequency_in_seconds = 60
      counter_specifiers = [
        "\\Processor(_Total)\\% Processor Time",
        "\\Processor(_Total)\\% Privileged Time",
        "\\Processor(_Total)\\% User Time",
        "\\Memory\\Available Bytes",
        "\\Memory\\% Committed Bytes In Use",
        "\\PhysicalDisk(_Total)\\% Disk Time",
        "\\PhysicalDisk(_Total)\\Disk Reads/sec",
        "\\PhysicalDisk(_Total)\\Disk Writes/sec",
        "\\LogicalDisk(_Total)\\% Free Space",
        "\\Network Interface(*)\\Bytes Total/sec"
      ]
    }
  ]

  # Windows Event Logs
  windows_event_logs = [
    {
      name    = "systemEvents"
      streams = ["Microsoft-Event"]
      x_path_queries = [
        "System!*[System[(Level=1 or Level=2 or Level=3)]]"
      ]
    },
    {
      name    = "applicationEvents"
      streams = ["Microsoft-Event"]
      x_path_queries = [
        "Application!*[System[(Level=1 or Level=2 or Level=3)]]"
      ]
    }
  ]

  # Log Analytics Destination
  log_analytics_destinations = [
    {
      name                  = "primaryWorkspace"
      workspace_resource_id = azurerm_log_analytics_workspace.main.id
    }
  ]

  # Data Flow
  data_flows = [
    {
      streams      = ["Microsoft-Perf", "Microsoft-Event"]
      destinations = ["primaryWorkspace"]
    }
  ]

  # Associate with VMs
  target_resource_ids = [
    azurerm_windows_virtual_machine.dc1.id,
    azurerm_windows_virtual_machine.sql1.id
  ]

  tags = {
    Environment = "Production"
    Team        = "Platform"
  }
}
```

---

## Custom Log Collection

Collect custom application logs with defined schema and pattern matching.

```hcl
module "dcr_custom_logs" {
  source = "github.com/deviant101/terraform-azurerm-data-collection-rule"

  name                = "dcr-custom-application-logs"
  resource_group_name = azurerm_resource_group.example.name
  location            = azurerm_resource_group.example.location
  kind                = "Linux"
  description         = "Custom application log collection"

  # Custom Log Files
  log_files = [
    {
      name          = "applicationLogs"
      streams       = ["Custom-AppLog_CL"]
      file_patterns = [
        "/var/log/myapp/*.log",
        "/opt/application/logs/*.log"
      ]
      format = "text"
      settings = {
        record_start_timestamp_format = "ISO 8601"
      }
    }
  ]

  # Define the schema for custom logs
  stream_declarations = [
    {
      stream_name = "Custom-AppLog_CL"
      columns = [
        { name = "TimeGenerated", type = "datetime" },
        { name = "RawData", type = "string" },
        { name = "Computer", type = "string" },
        { name = "Level", type = "string" },
        { name = "Message", type = "string" },
        { name = "Component", type = "string" }
      ]
    }
  ]

  # Log Analytics Destination
  log_analytics_destinations = [
    {
      name                  = "appWorkspace"
      workspace_resource_id = azurerm_log_analytics_workspace.apps.id
    }
  ]

  # Data Flow
  data_flows = [
    {
      streams      = ["Custom-AppLog_CL"]
      destinations = ["appWorkspace"]
    }
  ]

  target_resource_ids = [
    azurerm_linux_virtual_machine.app1.id,
    azurerm_linux_virtual_machine.app2.id
  ]

  tags = {
    Application = "MyApp"
    Environment = "Production"
  }
}
```

---

## Multi-Destination Routing

Route different data streams to different destinations for cost optimization and compliance.

```hcl
module "dcr_multi_destination" {
  source = "github.com/deviant101/terraform-azurerm-data-collection-rule"

  name                = "dcr-multi-destination"
  resource_group_name = azurerm_resource_group.example.name
  location            = azurerm_resource_group.example.location
  kind                = "Linux"

  # Performance Counters
  performance_counters = [
    {
      name                          = "perfCounters"
      streams                       = ["Microsoft-Perf", "Microsoft-InsightsMetrics"]
      sampling_frequency_in_seconds = 60
      counter_specifiers = [
        "Processor(*)\\% Processor Time",
        "Memory(*)\\Available MBytes"
      ]
    }
  ]

  # Syslog
  syslog = [
    {
      name           = "syslog"
      streams        = ["Microsoft-Syslog"]
      facility_names = ["auth", "authpriv", "syslog"]
      log_levels     = ["Warning", "Error", "Critical", "Alert", "Emergency"]
    }
  ]

  # Multiple Destinations
  log_analytics_destinations = [
    {
      name                  = "primaryWorkspace"
      workspace_resource_id = azurerm_log_analytics_workspace.primary.id
    }
  ]

  event_hub_destinations = [
    {
      name         = "securityEventHub"
      event_hub_id = azurerm_eventhub.security.id
    }
  ]

  storage_blob_destinations = [
    {
      name               = "archiveStorage"
      storage_account_id = azurerm_storage_account.archive.id
      container_name     = "logs"
    }
  ]

  enable_azure_monitor_metrics = true

  # Route different data to different destinations
  data_flows = [
    # Performance data to Log Analytics
    {
      streams      = ["Microsoft-Perf"]
      destinations = ["primaryWorkspace"]
    },
    # Metrics to Azure Monitor
    {
      streams      = ["Microsoft-InsightsMetrics"]
      destinations = ["azureMonitorMetrics-default"]
    },
    # Security logs to Event Hub for SIEM
    {
      streams      = ["Microsoft-Syslog"]
      destinations = ["securityEventHub"]
    },
    # All logs to storage for compliance
    {
      streams      = ["Microsoft-Perf", "Microsoft-Syslog"]
      destinations = ["archiveStorage"]
    }
  ]

  target_resource_ids = [azurerm_linux_virtual_machine.vm.id]

  tags = {
    Purpose     = "Multi-Destination"
    Compliance  = "Required"
  }
}
```

---

## KQL Data Transformation

Use KQL queries to filter and transform data before ingestion to reduce costs.

```hcl
module "dcr_transformed" {
  source = "github.com/deviant101/terraform-azurerm-data-collection-rule"

  name                = "dcr-with-transformation"
  resource_group_name = azurerm_resource_group.example.name
  location            = azurerm_resource_group.example.location
  kind                = "Linux"

  # Custom log files
  log_files = [
    {
      name          = "applicationLogs"
      streams       = ["Custom-AppLog_CL"]
      file_patterns = ["/var/log/myapp/*.log"]
      format        = "text"
    }
  ]

  # Custom stream declaration
  stream_declarations = [
    {
      stream_name = "Custom-AppLog_CL"
      columns = [
        { name = "TimeGenerated", type = "datetime" },
        { name = "RawData", type = "string" },
        { name = "Level", type = "string" }
      ]
    }
  ]

  # Log Analytics Destination
  log_analytics_destinations = [
    {
      name                  = "workspace"
      workspace_resource_id = azurerm_log_analytics_workspace.main.id
    }
  ]

  # Data flow with KQL transformation
  data_flows = [
    # Send only errors and critical logs
    {
      streams      = ["Custom-AppLog_CL"]
      destinations = ["workspace"]
      transform_kql = <<-EOT
        source
        | where Level in ('Error', 'Critical')
        | extend Severity = case(
            Level == 'Critical', 1,
            Level == 'Error', 2,
            3
          )
        | project TimeGenerated, RawData, Level, Severity
      EOT
      output_stream = "Custom-AppLog_Filtered_CL"
    }
  ]

  target_resource_ids = [azurerm_linux_virtual_machine.app.id]

  tags = {
    Purpose = "Cost Optimization"
  }
}
```

---

## IIS Web Server Monitoring

Monitor IIS web servers with performance counters and IIS logs.

```hcl
module "dcr_iis" {
  source = "github.com/deviant101/terraform-azurerm-data-collection-rule"

  name                = "dcr-iis-monitoring"
  resource_group_name = azurerm_resource_group.example.name
  location            = azurerm_resource_group.example.location
  kind                = "Windows"

  # IIS Performance Counters
  performance_counters = [
    {
      name                          = "iisPerfCounters"
      streams                       = ["Microsoft-Perf"]
      sampling_frequency_in_seconds = 30
      counter_specifiers = [
        "\\Web Service(_Total)\\Current Connections",
        "\\Web Service(_Total)\\Bytes Total/sec",
        "\\Web Service(_Total)\\Get Requests/sec",
        "\\Web Service(_Total)\\Post Requests/sec",
        "\\ASP.NET Applications(__Total__)\\Requests/Sec",
        "\\ASP.NET Applications(__Total__)\\Errors Total/Sec",
        "\\ASP.NET\\Requests Queued",
        "\\ASP.NET\\Requests Rejected"
      ]
    }
  ]

  # IIS Logs
  iis_logs = [
    {
      name    = "iisLogs"
      streams = ["Microsoft-W3CIISLog"]
    }
  ]

  # Log Analytics Destination
  log_analytics_destinations = [
    {
      name                  = "webWorkspace"
      workspace_resource_id = azurerm_log_analytics_workspace.web.id
    }
  ]

  # Data Flow
  data_flows = [
    {
      streams      = ["Microsoft-Perf", "Microsoft-W3CIISLog"]
      destinations = ["webWorkspace"]
    }
  ]

  target_resource_ids = [
    azurerm_windows_virtual_machine.iis1.id,
    azurerm_windows_virtual_machine.iis2.id
  ]

  tags = {
    Application = "IIS"
    Environment = "Production"
  }
}
```

---

## Security Monitoring (Syslog)

Enhanced security monitoring with detailed syslog collection.

```hcl
module "dcr_security" {
  source = "github.com/deviant101/terraform-azurerm-data-collection-rule"

  name                = "dcr-security-monitoring"
  resource_group_name = azurerm_resource_group.example.name
  location            = azurerm_resource_group.example.location
  kind                = "Linux"

  # Comprehensive Syslog Collection
  syslog = [
    {
      name           = "authLogs"
      streams        = ["Microsoft-Syslog"]
      facility_names = ["auth", "authpriv"]
      log_levels     = ["Debug", "Info", "Notice", "Warning", "Error", "Critical", "Alert", "Emergency"]
    },
    {
      name           = "securityLogs"
      streams        = ["Microsoft-Syslog"]
      facility_names = ["security"]
      log_levels     = ["Warning", "Error", "Critical", "Alert", "Emergency"]
    },
    {
      name           = "auditLogs"
      streams        = ["Microsoft-Syslog"]
      facility_names = ["local0", "local1"]
      log_levels     = ["Info", "Warning", "Error", "Critical"]
    }
  ]

  # Log Analytics Destination
  log_analytics_destinations = [
    {
      name                  = "securityWorkspace"
      workspace_resource_id = azurerm_log_analytics_workspace.security.id
    }
  ]

  # Event Hub for SIEM
  event_hub_destinations = [
    {
      name         = "siemEventHub"
      event_hub_id = azurerm_eventhub.siem.id
    }
  ]

  # Data Flow - dual destination
  data_flows = [
    {
      streams      = ["Microsoft-Syslog"]
      destinations = ["securityWorkspace", "siemEventHub"]
    }
  ]

  target_resource_ids = [
    azurerm_linux_virtual_machine.bastion.id,
    azurerm_linux_virtual_machine.jumpbox.id
  ]

  tags = {
    Purpose    = "Security"
    Compliance = "SOC2"
  }
}
```

---

## Azure Monitor Metrics

Send performance data to Azure Monitor Metrics for dashboard and alerting.

```hcl
module "dcr_metrics" {
  source = "github.com/deviant101/terraform-azurerm-data-collection-rule"

  name                = "dcr-azure-metrics"
  resource_group_name = azurerm_resource_group.example.name
  location            = azurerm_resource_group.example.location
  kind                = "Linux"

  # Performance counters for metrics
  performance_counters = [
    {
      name                          = "metricsCounters"
      streams                       = ["Microsoft-InsightsMetrics"]
      sampling_frequency_in_seconds = 60
      counter_specifiers = [
        "Processor(*)\\% Processor Time",
        "Memory(*)\\Available MBytes",
        "Logical Disk(*)\\% Free Space"
      ]
    }
  ]

  # Enable Azure Monitor Metrics
  enable_azure_monitor_metrics = true

  # Data Flow to Metrics
  data_flows = [
    {
      streams      = ["Microsoft-InsightsMetrics"]
      destinations = ["azureMonitorMetrics-default"]
    }
  ]

  target_resource_ids = [
    azurerm_linux_virtual_machine.vm1.id,
    azurerm_linux_virtual_machine.vm2.id
  ]

  tags = {
    Purpose = "Metrics"
  }
}
```

---

## Managed Identity Configuration

Use managed identity for secure authentication.

```hcl
# Create user-assigned identity
resource "azurerm_user_assigned_identity" "monitor" {
  name                = "monitor-identity"
  resource_group_name = azurerm_resource_group.example.name
  location            = azurerm_resource_group.example.location
}

# Assign permissions to identity
resource "azurerm_role_assignment" "monitor_metrics" {
  scope                = azurerm_log_analytics_workspace.main.id
  role_definition_name = "Monitoring Metrics Publisher"
  principal_id         = azurerm_user_assigned_identity.monitor.principal_id
}

# DCR with user-assigned identity
module "dcr_with_identity" {
  source = "github.com/deviant101/terraform-azurerm-data-collection-rule"

  name                = "dcr-with-managed-identity"
  resource_group_name = azurerm_resource_group.example.name
  location            = azurerm_resource_group.example.location
  kind                = "Linux"

  # Use user-assigned identity
  identity_type = "UserAssigned"
  identity_ids  = [azurerm_user_assigned_identity.monitor.id]

  performance_counters = [
    {
      name                          = "perfCounters"
      streams                       = ["Microsoft-Perf"]
      sampling_frequency_in_seconds = 60
      counter_specifiers            = ["Processor(*)\\% Processor Time"]
    }
  ]

  log_analytics_destinations = [
    {
      name                  = "workspace"
      workspace_resource_id = azurerm_log_analytics_workspace.main.id
    }
  ]

  data_flows = [
    {
      streams      = ["Microsoft-Perf"]
      destinations = ["workspace"]
    }
  ]

  target_resource_ids = [azurerm_linux_virtual_machine.vm.id]
}
```

---

## Complete Production Example

Comprehensive production setup with multiple data sources and destinations.

```hcl
data "azurerm_client_config" "current" {}

module "production_dcr" {
  source = "github.com/deviant101/terraform-azurerm-data-collection-rule"

  name                = "dcr-production-complete"
  resource_group_name = azurerm_resource_group.production.name
  location            = azurerm_resource_group.production.location
  kind                = "Linux"
  description         = "Comprehensive monitoring for production Linux VMs"

  # === DATA SOURCES ===

  # Performance Counters
  performance_counters = [
    {
      name                          = "systemMetrics"
      streams                       = ["Microsoft-Perf", "Microsoft-InsightsMetrics"]
      sampling_frequency_in_seconds = 60
      counter_specifiers = [
        "Processor(*)\\% Processor Time",
        "Processor(*)\\% Idle Time",
        "Memory(*)\\Available MBytes",
        "Memory(*)\\% Used Memory",
        "Logical Disk(*)\\% Free Space",
        "Logical Disk(*)\\Free Megabytes",
        "Logical Disk(*)\\Disk Reads/sec",
        "Logical Disk(*)\\Disk Writes/sec",
        "Network(*)\\Total Bytes Transmitted",
        "Network(*)\\Total Bytes Received"
      ]
    }
  ]

  # Syslog
  syslog = [
    {
      name           = "systemLogs"
      streams        = ["Microsoft-Syslog"]
      facility_names = ["auth", "authpriv", "cron", "daemon", "kern", "syslog"]
      log_levels     = ["Warning", "Error", "Critical", "Alert", "Emergency"]
    }
  ]

  # Custom Application Logs
  log_files = [
    {
      name          = "appLogs"
      streams       = ["Custom-AppLog_CL"]
      file_patterns = ["/var/log/app/*.log"]
      format        = "text"
    }
  ]

  # Custom Stream Declaration
  stream_declarations = [
    {
      stream_name = "Custom-AppLog_CL"
      columns = [
        { name = "TimeGenerated", type = "datetime" },
        { name = "RawData", type = "string" },
        { name = "Level", type = "string" }
      ]
    }
  ]

  # === DESTINATIONS ===

  # Primary Log Analytics
  log_analytics_destinations = [
    {
      name                  = "primaryWorkspace"
      workspace_resource_id = azurerm_log_analytics_workspace.primary.id
    }
  ]

  # Azure Monitor Metrics
  enable_azure_monitor_metrics = true

  # Event Hub for SIEM
  event_hub_destinations = [
    {
      name         = "siemEventHub"
      event_hub_id = azurerm_eventhub.siem.id
    }
  ]

  # Storage for archival
  storage_blob_destinations = [
    {
      name               = "archiveStorage"
      storage_account_id = azurerm_storage_account.logs.id
      container_name     = "logs"
    }
  ]

  # === DATA FLOWS ===

  data_flows = [
    # Performance to Log Analytics
    {
      streams      = ["Microsoft-Perf"]
      destinations = ["primaryWorkspace"]
    },
    # Metrics to Azure Monitor
    {
      streams      = ["Microsoft-InsightsMetrics"]
      destinations = ["azureMonitorMetrics-default"]
    },
    # Syslog to Event Hub (SIEM)
    {
      streams      = ["Microsoft-Syslog"]
      destinations = ["siemEventHub"]
    },
    # All data to storage (compliance)
    {
      streams      = ["Microsoft-Perf", "Microsoft-Syslog", "Custom-AppLog_CL"]
      destinations = ["archiveStorage"]
    },
    # Filtered app logs to Log Analytics
    {
      streams       = ["Custom-AppLog_CL"]
      destinations  = ["primaryWorkspace"]
      transform_kql = "source | where Level in ('Error', 'Critical')"
    }
  ]

  # Associate with VMs
  target_resource_ids = [
    azurerm_linux_virtual_machine.web1.id,
    azurerm_linux_virtual_machine.web2.id,
    azurerm_linux_virtual_machine.app1.id
  ]

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
    Team        = "Platform"
    CostCenter  = "Engineering"
    Criticality = "High"
  }
}
```

---

## Multi-Environment Setup

Manage DCRs across different environments with consistent patterns.

```hcl
locals {
  environments = {
    dev = {
      location            = "eastus"
      sampling_frequency  = 300  # 5 minutes
      log_levels         = ["Info", "Warning", "Error", "Critical"]
    }
    staging = {
      location            = "eastus"
      sampling_frequency  = 120  # 2 minutes
      log_levels         = ["Warning", "Error", "Critical"]
    }
    production = {
      location            = "eastus"
      sampling_frequency  = 60  # 1 minute
      log_levels         = ["Warning", "Error", "Critical", "Alert", "Emergency"]
    }
  }
}

module "dcr_environments" {
  source   = "github.com/deviant101/terraform-azurerm-data-collection-rule"
  for_each = local.environments

  name                = "dcr-${each.key}-monitoring"
  resource_group_name = azurerm_resource_group.monitoring[each.key].name
  location            = each.value.location
  kind                = "Linux"

  performance_counters = [
    {
      name                          = "systemCounters"
      streams                       = ["Microsoft-Perf"]
      sampling_frequency_in_seconds = each.value.sampling_frequency
      counter_specifiers = [
        "Processor(*)\\% Processor Time",
        "Memory(*)\\Available MBytes"
      ]
    }
  ]

  syslog = [
    {
      name           = "syslog"
      streams        = ["Microsoft-Syslog"]
      facility_names = ["syslog", "daemon"]
      log_levels     = each.value.log_levels
    }
  ]

  log_analytics_destinations = [
    {
      name                  = "workspace"
      workspace_resource_id = azurerm_log_analytics_workspace.monitoring[each.key].id
    }
  ]

  data_flows = [
    {
      streams      = ["Microsoft-Perf", "Microsoft-Syslog"]
      destinations = ["workspace"]
    }
  ]

  target_resource_ids = var.vm_ids[each.key]

  tags = {
    Environment = title(each.key)
    ManagedBy   = "Terraform"
  }
}

output "dcr_ids" {
  value = {
    for env, dcr in module.dcr_environments : env => dcr.id
  }
}
```

---

## Best Practices

### 1. Use Descriptive Names

```hcl
# Good
name = "dcr-production-linux-web-servers"
description = "Performance and security monitoring for production web servers"

# Avoid
name = "dcr1"
description = ""
```

### 2. Organize by Purpose

```hcl
# Security monitoring DCR
module "dcr_security" {
  # Only security-related data sources
}

# Performance monitoring DCR
module "dcr_performance" {
  # Only performance counters
}

# Application-specific DCR
module "dcr_application" {
  # Application custom logs
}
```

### 3. Use Variables for Reusability

```hcl
variable "common_linux_counters" {
  type = list(string)
  default = [
    "Processor(*)\\% Processor Time",
    "Memory(*)\\Available MBytes",
    "Logical Disk(*)\\% Free Space"
  ]
}

module "dcr" {
  performance_counters = [
    {
      counter_specifiers = var.common_linux_counters
      # ...
    }
  ]
}
```

### 4. Tag Consistently

```hcl
locals {
  common_tags = {
    ManagedBy   = "Terraform"
    Team        = var.team_name
    CostCenter  = var.cost_center
    Environment = var.environment
  }
}

module "dcr" {
  tags = merge(local.common_tags, {
    Purpose = "Monitoring"
  })
}
```

### 5. Cost Optimization

```hcl
# Adjust sampling frequency based on environment
sampling_frequency_in_seconds = var.environment == "production" ? 60 : 300

# Use KQL to filter data
data_flows = [
  {
    transform_kql = "source | where CounterValue > 80"  # Only high CPU
  }
]

# Archive to cheaper storage
storage_blob_destinations = [
  {
    storage_account_id = azurerm_storage_account.cold_tier.id
  }
]
```

---

## Troubleshooting

### Common Issues

#### 1. No Data Appearing in Destination

**Check:**
- Verify DCR association exists
- Check Azure Monitor Agent status on VM
- Validate data flow configuration
- Review agent logs

```bash
# Check DCR associations
az monitor data-collection rule association list \
  --resource <vm-resource-id>

# Check agent status (Linux)
sudo systemctl status azuremonitoragent

# Check agent status (Windows)
Get-Service AzureMonitorWindowsAgent

# View agent logs (Linux)
sudo tail -f /var/opt/microsoft/azuremonitoragent/log/mdsd.err
```

#### 2. VM Extension Installation Failed

**Solutions:**
- Ensure VM has managed identity
- Check VM has internet connectivity
- Verify VM OS version is supported
- Review extension logs in Azure Portal

#### 3. Transform KQL Errors

```hcl
# WRONG: Syntax error
transform_kql = "source | where Level = 'Error'"  # Use == not =

# CORRECT:
transform_kql = "source | where Level == 'Error'"

# WRONG: Column doesn't exist
transform_kql = "source | project NonExistentColumn"

# CORRECT: Use columns from stream declaration
transform_kql = "source | project TimeGenerated, RawData, Level"
```

#### 4. High Costs

**Optimization steps:**
1. Reduce sampling frequency
2. Filter data with transform KQL
3. Use tiered storage
4. Remove unnecessary counter specifiers
5. Separate critical vs. non-critical monitoring

---

For more information, refer to the main [README.md](README.md) or [Azure Monitor Documentation](https://learn.microsoft.com/en-us/azure/azure-monitor/).
