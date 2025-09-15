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
    # technitium = {
    #   # tflint-ignore: provider-version
    #   source = "registry.terraform.io/kenske/technitium"
    #   version = ">= 0.0.0" 
    # }
    #technitium-dns = {
    #  source = "registry.terraform.io/group-4/technitium-dns"
    #  version = ">= 0.0.0"
    #}
  }
}



# Set the variable value in *.tfvars file
# or using the -var="hcloud_token=..." CLI option
variable "hcloud_token" {
  sensitive   = true
  type        = string
}

# variable "cluster_name" {
#   type        = string
#   default     = "group-4"
  
# }

# variable "worker_node_public_ip" {
#   type        = string
  
# }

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

provider "technitium-dns" {}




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
      value = hcloud_server.Grp4control-plane-node-ml[2].ipv4_addressPlan: 1 to add, 0 to change, 0 to destroy.
╷
│ Error: Missing required argument
│ 
│ The argument "url" is required, but was not set.
╵
╷
│ Error: Invalid provider configuration
│ 
│ Provider "registry.terraform.io/kevynb/technitium" requires explicit
│ configuration. Add a provider block to the root module and configure the
│ provider's required arguments as described in the provider documentation.
│ 
╵
Releasing state lock. This may take a few moments...
Cleaning up project directory and file based variables 00:00
ERROR: Job failed: exit code 1
    },
    "worker-node-1" = {
      domain = "worker-node-1.group-4.doe24.chas-lab.dev"
      type = "A"
      value = "23.88.73.167"
    }
  }
}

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

# resource "technitium_dns_zone_record" "control_plane_dns" {
#   zone     = "ns1.chas-lab.dev"
#   domain   = "group-4.ns1.chas-lab.dev"
#   type     = "A"
# #  cname    = "ns1.chas-lab.dev"
#   comments = "CNAME Version"
#   ttl      = "300"

# #  depends_on = [technitium_dns_zone.example]

# }


#resource "technitium_dns_zone_record" "worker_dns" {
#  domain     = "*.${var.cluster_name}.ns1.chas-lab.dev"
#  type       = "A"
#  ttl        = 300
#  ip_address = var.worker_node_public_ip
#  zone       = "ns1.chas-lab.dev"
#  
#}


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

resource "technitium_record" "dns_record" {
  
  for_each = local.dns_records
  domain = each.value.domain
  type = each.value.type
  value = each.value.value

  ttl = 300
}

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