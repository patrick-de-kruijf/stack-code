variable "plan_name" {
  type = string
}

variable "app_name" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "sku" {
  type = string
}

variable "worker_count" {
  type = number
}

variable "zone_redundant" {
  type    = bool
  default = false
}

variable "enable_staging_slot" {
  type    = bool
  default = false
}

variable "subnet_id" {
  description = "Subnet for regional VNet integration."
  type        = string
}

variable "app_insights_connection_string" {
  type      = string
  sensitive = true
}

variable "log_analytics_workspace_id" {
  type = string
}

variable "app_settings" {
  type    = map(string)
  default = {}
}

variable "tags" {
  type = map(string)
}
