# Production-like: Premium v3, three instances, private endpoints.
workload    = "shop"
environment = "prd"
location    = "westeurope"

address_space = ["10.51.0.0/22"]

app_sku        = "P1v3"
instance_count = 3

enable_private_endpoints = true
enable_zone_redundancy   = false

tags = {
  owner      = "team-a"
  costcentre = "cc-4711"
}
