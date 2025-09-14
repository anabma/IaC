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
  default     = "ml-cluster"
  
}

variable "worker_node_public_ip" {
  type        = string
  
}

# Configure the Hetzner Cloud Provider
provider "hcloud" {
  token = var.hcloud_token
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




# Dynamiska A-records (IPv4)
data "hetznerdns_zone" "chas-lab-dev-grp4" {
  name = "chas-lab.dev"
}
resource "hetznerdns_record" "control-plane-node-ml" {
  count     = 3

  name      = "control-plane-node-ml-${count.index + 1}.${var.cluster_name}.k8s"
  type      = "A"
  ttl       = 300
  value     = hcloud_server.Grp4control-plane-node-ml[count.index].ipv4_address
  zone_id   = data.hetznerdns_zone.chas-lab-dev-grp4.id
}


resource "hetznerdns_record" "worker_node" {
  zone_id = data.hetznerdns_zone.chas-lab-dev-grp4.id

  # Exempel: *.ml-cluster.k8s.chas-lab.dev
  name    = "*.${var.cluster_name}.k8s"
  type    = "A"
  value   = var.worker_node_public_ip
  ttl     = 300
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