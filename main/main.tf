# Tell terraform to use the provider and select a version.
terraform {
  required_providers {
    hcloud = {
      source  = "hetznercloud/hcloud"
      version = "~> 1.45"
    }
  }
}


# Set the variable value in *.tfvars file
# or using the -var="hcloud_token=..." CLI option
variable "hcloud_token" {
  sensitive   = true 
}
variable "ssh_private_key_path" {
  type        = string
  description = "Path to the private SSH key"
}
variable "ssh_public_key" {
  description = "The public SSH key for the server"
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

resource "hcloud_network" "anabk8s-net" {
  name     = "anabk8s-net"
  ip_range = "10.0.0.0/8"
}

# 1 subnet

resource "hcloud_network_subnet" "anabk8s-subnet" {
  network_id   = hcloud_network.anabk8s-net.id
  type         = "cloud"
  network_zone = "eu-central"
  ip_range     = "10.0.0.0/16"
}

# 3 VM

resource "hcloud_server" "anabcontrol-plane-node" {
  count = 3

  name = "anabcontrol-plane-${count.index + 1}"
  server_type = "cpx11"
  image = "ubuntu-24.04"
  location = "hel1"
  keep_disk = "true"

  user_data = <<-EOT
  #cloud-config
  users:
    - name: anab
      groups: users, admin
      sudo: ALL=(ALL) NOPASSWD:ALL
      shell: /bin/bash
      ssh_authorized_keys:
        - "${var.ssh_public_key}"
  write_files:
    - content: |
        AllowUsers anab
        PermitRootLogin no
        PasswordAuthentication no
        Port 6622
      path: /etc/ssh/sshd_config.d/90-cloud-init.conf
  power_state:
    mode: reboot
    message: "Rebooting to apply SSH configuration changes."
    timeout: 30
    condition: True
  EOT
}

# Bind the servers to the net
resource "hcloud_server_network" "control-plane-srv-net" {
  count = length(hcloud_server.anabcontrol-plane-node)

  server_id  = hcloud_server.anabcontrol-plane-node[count.index].id
  network_id = hcloud_network.anabk8s-net.id
  ip         = "10.0.0.${count.index + 5}"
}

# Outputs

output "control-plane-ips" {
  value = hcloud_server.anabcontrol-plane-node[*].ipv4_address
}

