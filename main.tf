resource "azurerm_monitor_data_collection_rule" "dcr" {
  name                        = var.name
  resource_group_name         = var.resource_group_name
  location                    = var.location
  description                 = var.description
  kind                        = var.kind
  data_collection_endpoint_id = var.data_collection_endpoint_id

  # ========================================
  # DATA SOURCES - Performance Counters
  # ========================================

  dynamic "data_sources" {
    for_each = length(var.performance_counters) > 0 || length(var.windows_event_logs) > 0 || length(var.syslog) > 0 || length(var.iis_logs) > 0 ? [1] : []
    content {
      
      # Performance Counters
      dynamic "performance_counter" {
        for_each = var.performance_counters
        content {
          name                          = performance_counter.value.name
          streams                       = performance_counter.value.streams
          sampling_frequency_in_seconds = performance_counter.value.sampling_frequency_in_seconds
          counter_specifiers            = performance_counter.value.counter_specifiers
        }
      }

      # Windows Event Logs
      dynamic "windows_event_log" {
        for_each = var.windows_event_logs
        content {
          name           = windows_event_log.value.name
          streams        = windows_event_log.value.streams
          x_path_queries = windows_event_log.value.x_path_queries
        }
      }

      # Syslog (Linux)
      dynamic "syslog" {
        for_each = var.syslog
        content {
          name           = syslog.value.name
          streams        = syslog.value.streams
          facility_names = syslog.value.facility_names
          log_levels     = syslog.value.log_levels
        }
      }

      # IIS Logs
      dynamic "iis_log" {
        for_each = var.iis_logs
        content {
          name           = iis_log.value.name
          streams        = iis_log.value.streams
          log_directories = lookup(iis_log.value, "log_directories", null)
        }
      }

      # Log Files
      dynamic "log_file" {
        for_each = var.log_files
        content {
          name          = log_file.value.name
          streams       = log_file.value.streams
          file_patterns = log_file.value.file_patterns
          format        = log_file.value.format

          dynamic "settings" {
            for_each = lookup(log_file.value, "settings", null) != null ? [log_file.value.settings] : []
            content {
              text {
                record_start_timestamp_format = settings.value.record_start_timestamp_format
              }
            }
          }
        }
      }

      # Extensions (for custom data sources)
      dynamic "extension" {
        for_each = var.extensions
        content {
          name           = extension.value.name
          streams        = extension.value.streams
          extension_name = extension.value.extension_name
          extension_json = extension.value.extension_json
        }
      }
    }
  }

  # ========================================
  # DESTINATIONS
  # ========================================

  destinations {
    # Log Analytics Workspace
    dynamic "log_analytics" {
      for_each = var.log_analytics_destinations
      content {
        name                  = log_analytics.value.name
        workspace_resource_id = log_analytics.value.workspace_resource_id
      }
    }

    # Azure Monitor Metrics
    dynamic "azure_monitor_metrics" {
      for_each = var.enable_azure_monitor_metrics ? [1] : []
      content {
        name = var.azure_monitor_metrics_name
      }
    }

    # Event Hub
    dynamic "event_hub" {
      for_each = var.event_hub_destinations
      content {
        name                = event_hub.value.name
        event_hub_id        = event_hub.value.event_hub_id
      }
    }

    # Storage Account
    dynamic "storage_blob" {
      for_each = var.storage_blob_destinations
      content {
        name              = storage_blob.value.name
        storage_account_id = storage_blob.value.storage_account_id
        container_name     = storage_blob.value.container_name
      }
    }
  }

  # ========================================
  # DATA FLOWS
  # ========================================

  dynamic "data_flow" {
    for_each = var.data_flows
    content {
      streams       = data_flow.value.streams
      destinations  = data_flow.value.destinations
      transform_kql = lookup(data_flow.value, "transform_kql", null)
      output_stream = lookup(data_flow.value, "output_stream", null)
    }
  }

  # ========================================
  # STREAM DECLARATIONS (for custom logs)
  # ========================================

  dynamic "stream_declaration" {
    for_each = var.stream_declarations
    content {
      stream_name = stream_declaration.value.stream_name

      dynamic "column" {
        for_each = stream_declaration.value.columns
        content {
          name = column.value.name
          type = column.value.type
        }
      }
    }
  }

  # ========================================
  # IDENTITY (for managed identity)
  # ========================================

  dynamic "identity" {
    for_each = var.identity_type != null ? [1] : []
    content {
      type         = var.identity_type
      identity_ids = var.identity_ids
    }
  }

  tags = var.tags
}

# ========================================
# DATA COLLECTION RULE ASSOCIATIONS
# ========================================

resource "azurerm_monitor_data_collection_rule_association" "dcr_association" {
  count = length(var.target_resource_ids)

  name                    = "configurationAccessEndpoint"
  target_resource_id      = var.target_resource_ids[count.index]
  data_collection_rule_id = azurerm_monitor_data_collection_rule.dcr.id
  description             = "Association for DCR to install and configure Azure Monitor Agent"
}

# Add a VM extension resource to explicitly install Azure Monitor Agent
resource "azurerm_virtual_machine_extension" "ama_linux" {
  count = var.kind == "Linux" ? length(var.target_resource_ids) : 0

  name                       = "AzureMonitorLinuxAgent"
  virtual_machine_id         = var.target_resource_ids[count.index]
  publisher                  = "Microsoft.Azure.Monitor"
  type                       = "AzureMonitorLinuxAgent"
  type_handler_version       = "1.28"
  auto_upgrade_minor_version = true
  automatic_upgrade_enabled  = true

  depends_on = [azurerm_monitor_data_collection_rule.dcr]
}

resource "azurerm_virtual_machine_extension" "ama_windows" {
  count = var.kind == "Windows" ? length(var.target_resource_ids) : 0

  name                       = "AzureMonitorWindowsAgent"
  virtual_machine_id         = var.target_resource_ids[count.index]
  publisher                  = "Microsoft.Azure.Monitor"
  type                       = "AzureMonitorWindowsAgent"
  type_handler_version       = "1.18"
  auto_upgrade_minor_version = true
  automatic_upgrade_enabled  = true

  depends_on = [azurerm_monitor_data_collection_rule.dcr]
}
