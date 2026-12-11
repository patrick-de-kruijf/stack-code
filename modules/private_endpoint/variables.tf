variable "name" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "virtual_network_id" {
  type = string
}

variable "target_resource_id" {
  type = string
}

variable "subresource_name" {
  description = "Sub-resource to connect to, for example vault or blob."
  type        = string
}

variable "dns_zone_name" {
  description = "Private DNS zone for the sub-resource, for example privatelink.vaultcore.azure.net."
  type        = string
}

variable "tags" {
  type = map(string)
}
