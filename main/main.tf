# Tell terraform to use the provider and select a version.
terraform {
  required_version = "1.12.2"
  backend "http" {
    
  }
  required_providers {
    hcloud = {
      source  = "hetznercloud/hcloud"
      version = "~> 1.45"
    }
    local = {
      source = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}


# Set the variable value in *.tfvars file
# or using the -var="hcloud_token=..." CLI option
variable "hcloud_token" {
  sensitive   = true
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

resource "hcloud_server" "Grp4control-plane-nodet-ml" {
  count = 3

  name = "Grp4control-plane-${count.index + 1}"
  server_type = "cpx11"
  image = "ubuntu-24.04"
  location = "hel1"
  keep_disk = "true"
  user_data = file("cloud-init.yaml")
  #user_data = <<-EOT
  ##cloud-config
  #users:
    #- name: gg
      #groups: users, admin
      #sudo: ALL=(ALL) NOPASSWD:ALL
      #shell: /bin/bash
      #ssh_authorized_keys:
        #- "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIC+VzGlZiW20EkPc7L7n6v2ZiIFwGdeEMIjB/tA6ehuJ"
    #- name: ml
      #groups: users, admin
      #sudo: ALL=(ALL) NOPASSWD:ALL
      #shell: /bin/bash
      #ssh_authorized_keys:
        #- "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAMaLmf++pvom5veHYUrClZGHQel55LMm5xnD49uCoJe root@566cc736987f"
  #write_files:
    #- content: |
        #AllowUsers gg ml
        #PermitRootLogin no
        #PasswordAuthentication no
        #Port 6622
      #path: /etc/ssh/sshd_config.d/90-cloud-init.conf
  #power_state:
    #mode: reboot
    #message: "Rebooting to apply SSH configuration changes."
    #timeout: 30
    #condition: True
  #EOT
}

# Bind the servers to the net
resource "hcloud_server_network" "control-plane-srv-net" {
  count = length(hcloud_server.Grp4control-plane-nodet-ml)

  server_id  = hcloud_server.Grp4control-plane-nodet-ml[count.index].id
  network_id = hcloud_network.Grp4k8s-net-ml.id
  ip         = "10.0.0.${count.index + 5}"
}

# Outputs

output "control-plane-ips" {
  value = hcloud_server.Grp4control-plane-nodet-ml[*].ipv4_address
}

output "inventory-ml" {
  value = {
    for id, server in hcloud_server.Grp4control-plane-nodet-ml:
    "control_plane_${id+1}" => server.ipv4_address
  }
}

resource "local_file" "ansible_inventory" {
  filename = "${path.module}/../CMT/inventory.yaml"

  content = templatefile("${path.module}/../CMT/inventory.tmpl", {
    servers = {
      for id, server in hcloud_server.Grp4control-plane-nodet-ml:
      "control_plane_${id+1}" => server.ipv4_address
    }
  })
}