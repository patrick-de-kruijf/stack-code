# Cheapest possible stack: B1, one instance, every switch off. Kept running in the test tenant.
workload    = "shop"
environment = "dev"
location    = "westeurope"

address_space = ["10.50.0.0/22"]

app_sku        = "B1"
instance_count = 1

tags = {
  owner      = "team-a"
  costcentre = "cc-4711"
}
