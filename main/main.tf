# Tell terraform to use the provider and select a version.
terraform {
  required_version = "1.12.2"
  backend "http" {
    
  }
  required_providers {
    hcloud = {
      source  = "hetznercloud/hcloud"
      version = "~> 1.52"
    }
    local = {
      source = "hashicorp/local"
      version = "~> 2.5"
    }
    hetznerdns = {
      source  = "timohirt/hetznerdns"
      version = "2.2.0"  # exempel, välj senaste stabila version
    }
    technitium = {
      source = "kevynb/technitium"
      version = ">=0.2.0"
    }
  }
}

# Set the variable value in *.tfvars file
# or using the -var="hcloud_token=..." CLI option
variable "hcloud_token" {
  sensitive   = true
  type        = string
}

variable "technitium_token" {
  type        = string
  sensitive   = true
}

# Configure the Hetzner Cloud Provider
provider "hcloud" {
  token = var.hcloud_token
}

provider "technitium" {
  url = "http://ns1.chas-lab.dev"
  token = var.technitium_token
}

#locals {
#  dns_records = {
#    "control_plane-1" = {
#      domain = "control-plane-1.group-4.doe24.chas-lab.dev"
#      type = "A"
#      value = hcloud_server.Grp4control-plane-node[0].ipv4_address
#    },
#    "control_plane-2" = {
#      domain = "control-plane-2.group-4.doe24.chas-lab.dev"
#      type = "A"
#      value = hcloud_server.Grp4control-plane-node[1].ipv4_address
#    },
#    "control_plane-3" = {
#      domain = "control-plane-3.group-4.doe24.chas-lab.dev"
#      type = "A"
#      value = hcloud_server.Grp4control-plane-node[2].ipv4_address
#    },
#    "worker-node-1" = {
#      domain = "worker-node-1.group-4.doe24.chas-lab.dev"
#      type = "A"
#      value = "23.88.73.167"
#    }
#  }
#}

#=======================================================
#           INFRA
#=======================================================

# 1 cloud network
resource "hcloud_network" "Grp4k8s-net" {
  name     = "Grp4k8s-net"
  ip_range = "10.0.0.0/8"
}

# 1 subnet
resource "hcloud_network_subnet" "Grp4k8s-subnet" {
  network_id   = hcloud_network.Grp4k8s-net.id
  type         = "cloud"
  network_zone = "eu-central"
  ip_range     = "10.0.0.0/16"
}

# 3 VM
resource "hcloud_server" "Grp4control-plane-node" {
  count = 3

  name = "Grp4control-plane-${count.index + 1}"
  server_type = "cpx11"
  image = "ubuntu-24.04"
  location = "hel1"
  keep_disk = "true"
  user_data = file("cloud-init.yaml")

}

# Bind the servers to the net
resource "hcloud_server_network" "control-plane-srv-net" {
  count = length(hcloud_server.Grp4control-plane-node)

  server_id  = hcloud_server.Grp4control-plane-node[count.index].id
  network_id = hcloud_network.Grp4k8s-net.id
  ip         = "10.0.0.${count.index + 5}"
}

###DNS RECORDS; TOGGLE IF EXSISTS
###
#resource "technitium_record" "worker-node-dns" {
#  domain = "worker-node-1.group-4.doe24.chas-lab.dev"
#  type = "A"
#  value = "23.88.73.167"
#  ttl = 300
#}
#
#resource "technitium_record" "control-plane-dns" {
#  
#  for_each = { for id, server in hcloud_server.Grp4control-plane-node: id => server}
#  #domain = "${each.value.name}.group-4.doe24.chas-lab.dev"
#  domain = "control-plane-${each.key}.group-4.doe24.chas-lab.dev"
#  type = "A"
#  value = each.value.ipv4_address
#  ttl = 300
#}
###
###DNS RECORDS END

resource "local_file" "ansible_inventory" {
  filename = "${path.module}/../CMT/inventory.yaml"

  content = templatefile("${path.module}/../CMT/inventory.tmpl", {
    servers = {
      for id, server in hcloud_server.Grp4control-plane-node:
      "control_plane_${id+1}" => server.ipv4_address
    }
  })
}

# Outputs
output "control-plane-ips" {
  value = hcloud_server.Grp4control-plane-node[*].ipv4_address
}

output "inventory" {
  value = {
    for id, server in hcloud_server.Grp4control-plane-node:
    "control_plane_${id+1}" => server.ipv4_address
  }
}