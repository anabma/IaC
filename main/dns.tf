terraform {
  required_version = "1.12.2"
}

### VARIABLES ###
variable "technitium_token" {
  type        = string
  sensitive   = true
}

### PROVIDERS ###
provider "technitium" {
  url = "http://ns1.chas-lab.dev"
  token = var.technitium_token
}

variable "dns-control-plane" {
  type = bool
}

variable "dns-worker" {
  type = bool
}

###DNS RECORDS; TOGGLE IF EXSISTS
###
resource "technitium_record" "worker-node-dns" {
  count = !var.dns-worker ? 1 : 0
  domain = "worker-node-1.group-4.doe24.chas-lab.dev"
  type = "A"
  value = "23.88.73.167"
  ttl = 300
}

resource "technitium_record" "control-plane-dns" {
  for_each = { for id, server in hcloud_server.Grp4control-plane-node: id => server if !var.dns-control-plane}
  #domain = "${each.value.name}.group-4.doe24.chas-lab.dev"
  domain = "control-plane-${each.key}.group-4.doe24.chas-lab.dev"
  type = "A"
  value = each.value.ipv4_address
  ttl = 300
}
###
###DNS RECORDS END

output "dnss" {
  value = [
    "dns-worker exsists: ${var.dns-worker}",
    "dns-control-plane exsists: ${var.dns-control-plane}" 
  ]
}