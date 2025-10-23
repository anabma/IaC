terraform {
  required_version = "1.12.2"
}

variable "Key_name" {
  type        = string
  sensitive   = true
}
variable "Key_algorithm" {
  type        = string
  sensitive   = true
}
variable "Key_secret" {
  type        = string
  sensitive   = true
}
#variable "server_name" {
#  type        = string
#  sensitive   = true
#}

provider "dns" {
  update {
    server        = "ns1.chas-lab.dev"
    key_name      = var.Key_name
    key_algorithm = var.Key_algorithm
    key_secret    = var.Key_secret
  }
}

resource "dns_a_record_set" "worker-node-dns" {
  zone = "group-4.doe24.chas-lab.dev."
  name = "worker-node-1"
  addresses = [
    "23.88.73.167"
  ]
  ttl = 300
}

resource "dns_a_record_set" "control-plane-dns" {
  for_each = { for id, server in hcloud_server.Grp4control-plane-node: id => server }
  zone = "group-4.doe24.chas-lab.dev."
  name = "control-plane-${each.key}"
  addresses = [ each.value.ipv4_address ]
  ttl = 300
}

#resource "dns_a_record_set" "wildcard-dns" {
#  zone = "group-4.doe24.chas-lab.dev."
#  name = "*"
#  addresses = [
#    "23.88.73.167"
#  ]
#  ttl = 300
#}

#output "dnss" {
#  value = [
#    "dns-worker: ${ tostring(dns_a_record_set.worker-node-dns) }",
#    "dns-control-plane: ${ tostring(dns_a_record_set.control-plane-dns) }" 
#  ]
#}