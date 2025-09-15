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
      # tflint-ignore: provider-version
      source = "registry.terraform.io/kenske/technitium"
      version = ">= 0.0.0" 
    }
    # technitium-dns = {
    #   source = "registry.terraform.io/group4/technitium-dns"
    # }
  }
}



# Set the variable value in *.tfvars file
# or using the -var="hcloud_token=..." CLI option
variable "hcloud_token" {
  sensitive   = true
  type        = string
}

variable "cluster_name" {
  type        = string
  default     = "group-4"
  
}

variable "worker_node_public_ip" {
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
  host = "http://ns1.chas-lab.dev"
  token = var.technitium_token
}

# provider "technitium-dns" {}


# locals {
#   records = {
#     "srv" = {
#       type     = "A",
#       domain   = "ns1.chas-lab.dev",
#       priority = 10,
#       weight   = 5,
#       port     = 443,
#       target   = "group-4.ns1.chas-lab.dev",
#     },
#     "txt" = {
#       type   = "TXT",
#       domain = "verification.mydomain.com",
#       text   = "sample-verification-string",
#     },
#   }
# }

#=======================================================
#           INFRA
#=======================================================

# 1 cloud network

resource "hcloud_network" "Grp4k8s-net-ml" {
  name     = "Grp4k8s-net-ml"
  ip_range = "10.0.0.0/8"
}

# 1 subnet

resource "hcloud_network_subnet" "Grp4k8s-subnet-ml" {
  network_id   = hcloud_network.Grp4k8s-net-ml.id
  type         = "cloud"
  network_zone = "eu-central"
  ip_range     = "10.0.0.0/16"
}

# 3 VM

resource "hcloud_server" "Grp4control-plane-node-ml" {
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
  count = length(hcloud_server.Grp4control-plane-node-ml)

  server_id  = hcloud_server.Grp4control-plane-node-ml[count.index].id
  network_id = hcloud_network.Grp4k8s-net-ml.id
  ip         = "10.0.0.${count.index + 5}"
}





# resource "technitium_dns_zone" "dns_zone" {
#   name                       = "ns1.chas-lab.dev"
#   type                       = "Primary"
#   use_soa_serial_date_scheme = true
# }

# resource "technitium_dns_zone_record" "control_plane_dns" {
#   count      = 3
#   domain     = "Grp4control-plane-${count.index + 1}.${var.cluster_name}.ns1.chas-lab.dev"
#   type       = "A"
#   ttl        = 300
#   ip_address = hcloud_server.Grp4control-plane-node-ml[count.index].ipv4_address
#   zone       = "ns1.chas-lab.dev"

# }

resource "technitium_dns_zone_record" "control_plane_dns" {
  zone     = "ns1.chas-lab.dev"
  domain   = "group-4.ns1.chas-lab.dev"
  type     = "A"
#  cname    = "ns1.chas-lab.dev"
  comments = "CNAME Version"
  ttl      = "300"

#  depends_on = [technitium_dns_zone.example]

}


resource "technitium_dns_zone_record" "worker_dns" {
  domain     = "*.${var.cluster_name}.ns1.chas-lab.dev"
  type       = "A"
  ttl        = 300
  ip_address = var.worker_node_public_ip
  zone       = "ns1.chas-lab.dev"
  
}


# resource "technitium_record" "multiple_records" {
#   for_each = local.records
#   domain   = each.value.domain
#   type     = each.value.type
#   ttl      = lookup(each.value, "ttl", 3600)
#   priority = lookup(each.value, "priority", null)
#   weight   = lookup(each.value, "weight", null)
#   port     = lookup(each.value, "port", null)
#   target   = lookup(each.value, "target", null)
#   text     = lookup(each.value, "text", null)
# }

# Outputs

output "control-plane-ips" {
  value = hcloud_server.Grp4control-plane-node-ml[*].ipv4_address
}

output "inventory-ml" {
  value = {
    for id, server in hcloud_server.Grp4control-plane-node-ml:
    "control_plane_${id+1}" => server.ipv4_address
  }
}

resource "local_file" "ansible_inventory" {
  filename = "${path.module}/../CMT/inventory.yaml"

  content = templatefile("${path.module}/../CMT/inventory.tmpl", {
    servers = {
      for id, server in hcloud_server.Grp4control-plane-node-ml:
      "control_plane_${id+1}" => server.ipv4_address
    }
  })
}