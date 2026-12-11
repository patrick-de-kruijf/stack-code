variable "profile_name" {
  type = string
}

variable "endpoint_name" {
  type = string
}

variable "waf_policy_name" {
  description = "Letters and digits only."
  type        = string
}

variable "resource_group_name" {
  type = string
}

variable "origin_host_name" {
  type = string
}

variable "tags" {
  type = map(string)
}
