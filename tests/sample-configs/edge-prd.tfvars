# Front Door with a WAF policy in front of a small web app.
workload    = "edge"
environment = "prd"
location    = "westeurope"

address_space = ["10.52.0.0/22"]

app_sku = "S1"
instance_count = 1

enable_front_door_waf = true

tags = {
  owner      = "team-a"
  costcentre = "cc-4711"
}
