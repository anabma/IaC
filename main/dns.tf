terraform {
  required_version = "1.12.2"
  backend "http" {
    
  }
  required_providers {
    technitium = {
      source = "kevynb/technitium"
      version = ">=0.2.0"
    }
  }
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

### RESOURCES ###
resource "technitium_record" "dns_record" {
  
  for_each = local.dns_records
  domain = each.value.domain
  type = each.value.type
  value = each.value.value

  ttl = 300
}

locals {
  dns_records = {
    "control_plane-1" = {
      domain = "control-plane-1.group-4.doe24.chas-lab.dev"
      type = "A"
      value = hcloud_server.Grp4control-plane-node-ml[0].ipv4_address
    },
    "control_plane-2" = {
      domain = "control-plane-2.group-4.doe24.chas-lab.dev"
      type = "A"
      value = hcloud_server.Grp4control-plane-node-ml[1].ipv4_address
    },
    "control_plane-3" = {
      domain = "control-plane-3.group-4.doe24.chas-lab.dev"
      type = "A"
      value = hcloud_server.Grp4control-plane-node-ml[2].ipv4_address
    },
    "worker-node-1" = {
      domain = "worker-node-1.group-4.doe24.chas-lab.dev"
      type = "A"
      value = "23.88.73.167"
    }
  }
}
