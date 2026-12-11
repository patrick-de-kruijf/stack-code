# The configuration surface of the stack. Everything a team may choose is a variable here;
# everything else is an opinion that lives in the code.

variable "workload" {
  description = "Short workload name, used in every resource name."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{1,9}$", var.workload))
    error_message = "workload must be 2-10 lowercase letters or digits and start with a letter."
  }
}

variable "environment" {
  description = "Environment name, used in every resource name."
  type        = string

  validation {
    condition     = contains(["dev", "tst", "prd"], var.environment)
    error_message = "environment must be one of: dev, tst, prd."
  }
}

variable "location" {
  description = "Azure region for all resources."
  type        = string

  validation {
    condition     = contains(["westeurope", "northeurope", "swedencentral", "germanywestcentral"], var.location)
    error_message = "location must be one of the regions the platform team supports: westeurope, northeurope, swedencentral, germanywestcentral."
  }
}

variable "address_space" {
  description = "Address space of the virtual network. The stack carves two /24 subnets out of the first range, so use at least a /22."
  type        = list(string)
  default     = ["10.0.0.0/22"]

  validation {
    condition     = length(var.address_space) > 0 && alltrue([for c in var.address_space : can(cidrhost(c, 0))])
    error_message = "address_space must contain valid CIDR ranges."
  }
}

variable "app_sku" {
  description = "App Service plan SKU."
  type        = string
  default     = "B1"

  validation {
    condition     = contains(["B1", "B2", "B3", "S1", "S2", "S3", "P0v3", "P1v3", "P2v3", "P3v3"], var.app_sku)
    error_message = "app_sku must be one of: B1, B2, B3, S1, S2, S3, P0v3, P1v3, P2v3, P3v3."
  }
}

variable "worker_count" {
  description = "Number of App Service plan instances. Renamed from instance_count in v2.0.0."
  type        = number
  default     = 1

  validation {
    condition     = var.worker_count >= 1 && var.worker_count <= 10
    error_message = "worker_count must be between 1 and 10."
  }
}

variable "enable_private_endpoints" {
  description = "Put Key Vault and the storage account behind private endpoints (adds roughly 2 x 7 USD per month)."
  type        = bool
  default     = false
}

variable "enable_zone_redundancy" {
  description = "Spread the App Service plan and the storage account over availability zones. Needs a Premium v3 SKU and at least two instances."
  type        = bool
  default     = false
}

variable "enable_front_door_waf" {
  description = "Put Azure Front Door with a WAF policy in front of the web app."
  type        = bool
  default     = false
}

variable "enable_staging_slot" {
  description = "Add a staging deployment slot to the web app. Needs a Standard or Premium SKU."
  type        = bool
  default     = false
}

variable "key_vault_purge_protection" {
  description = "Enable purge protection on the Key Vault. Cannot be turned off again once enabled. Default changed to true in v2.0.0."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags added to every resource. owner and costcentre are required."
  type        = map(string)

  validation {
    condition     = alltrue([for k in ["owner", "costcentre"] : contains(keys(var.tags), k)])
    error_message = "tags must contain at least: owner, costcentre."
  }
}
