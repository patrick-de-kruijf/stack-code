# Zone redundant, private, with a staging slot, in another region.
workload    = "portal"
environment = "prd"
location    = "swedencentral"

address_space = ["10.53.0.0/22"]

app_sku = "P2v3"
instance_count = 3

enable_private_endpoints = true
enable_zone_redundancy   = true
enable_staging_slot      = true

tags = {
  owner      = "customer-x"
  costcentre = "cx-2290"
}
