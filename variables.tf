variable "name" {
  description = "Name of the Data Collection Rule"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region for the Data Collection Rule"
  type        = string
}

variable "description" {
  description = "Description of the Data Collection Rule"
  type        = string
  default     = ""
}

variable "kind" {
  description = "Kind of the Data Collection Rule (Linux, Windows, or null for both)"
  type        = string
  default     = null
  validation {
    condition     = var.kind == null || contains(["Linux", "Windows"], var.kind)
    error_message = "Kind must be null, 'Linux', or 'Windows'"
  }
}

variable "data_collection_endpoint_id" {
  description = "ID of the Data Collection Endpoint (optional)"
  type        = string
  default     = null
}

# ========================================
# DATA SOURCES
# ========================================

variable "performance_counters" {
  description = "Performance counter data sources"
  type = list(object({
    name                          = string
    streams                       = list(string)
    sampling_frequency_in_seconds = number
    counter_specifiers            = list(string)
  }))
  default = []
}

variable "windows_event_logs" {
  description = "Windows Event Log data sources"
  type = list(object({
    name           = string
    streams        = list(string)
    x_path_queries = list(string)
  }))
  default = []
}

variable "syslog" {
  description = "Syslog data sources for Linux"
  type = list(object({
    name           = string
    streams        = list(string)
    facility_names = list(string)
    log_levels     = list(string)
  }))
  default = []
}

variable "iis_logs" {
  description = "IIS log data sources"
  type = list(object({
    name            = string
    streams         = list(string)
    log_directories = optional(list(string))
  }))
  default = []
}

variable "log_files" {
  description = "Custom log file data sources"
  type = list(object({
    name          = string
    streams       = list(string)
    file_patterns = list(string)
    format        = string
    settings = optional(object({
      record_start_timestamp_format = string
    }))
  }))
  default = []
}

variable "extensions" {
  description = "Extension data sources for custom collection"
  type = list(object({
    name           = string
    streams        = list(string)
    extension_name = string
    extension_json = string
  }))
  default = []
}

# ========================================
# DESTINATIONS
# ========================================

variable "log_analytics_destinations" {
  description = "Log Analytics workspace destinations"
  type = list(object({
    name                  = string
    workspace_resource_id = string
  }))
  default = []
}

variable "enable_azure_monitor_metrics" {
  description = "Enable Azure Monitor Metrics as destination"
  type        = bool
  default     = false
}

variable "azure_monitor_metrics_name" {
  description = "Name for Azure Monitor Metrics destination"
  type        = string
  default     = "azureMonitorMetrics-default"
}

variable "event_hub_destinations" {
  description = "Event Hub destinations"
  type = list(object({
    name         = string
    event_hub_id = string
  }))
  default = []
}

variable "storage_blob_destinations" {
  description = "Storage Blob destinations"
  type = list(object({
    name               = string
    storage_account_id = string
    container_name     = string
  }))
  default = []
}

# ========================================
# DATA FLOWS
# ========================================

variable "data_flows" {
  description = "Data flow configurations"
  type = list(object({
    streams       = list(string)
    destinations  = list(string)
    transform_kql = optional(string)
    output_stream = optional(string)
  }))
  default = []
}

# ========================================
# STREAM DECLARATIONS
# ========================================

variable "stream_declarations" {
  description = "Custom stream declarations for custom logs"
  type = list(object({
    stream_name = string
    columns = list(object({
      name = string
      type = string
    }))
  }))
  default = []
}

# ========================================
# IDENTITY
# ========================================

variable "identity_type" {
  description = "Type of managed identity (SystemAssigned, UserAssigned, or null)"
  type        = string
  default     = null
  validation {
    condition     = var.identity_type == null || contains(["SystemAssigned", "UserAssigned"], var.identity_type)
    error_message = "Identity type must be null, 'SystemAssigned', or 'UserAssigned'"
  }
}

variable "identity_ids" {
  description = "List of User Assigned Identity IDs (required if identity_type is UserAssigned)"
  type        = list(string)
  default     = []
}

# ========================================
# ASSOCIATIONS
# ========================================

variable "target_resource_ids" {
  description = "List of resource IDs to associate with this DCR (VMs, VM Scale Sets, etc.)"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags to apply to the Data Collection Rule"
  type        = map(string)
  default     = {}
}
