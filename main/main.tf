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
  sensitive = true
}

# Configure the Hetzner Cloud Provider
provider "hcloud" {
  token = var.hcloud_token
}

# PLAN
#1.  cloud network x1
#  https://registry.terraform.io/providers/hetznercloud/hcloud/latest/docs/resources/network
#2.  cloud network subnet x1
#  https://registry.terraform.io/providers/hetznercloud/hcloud/latest/docs/resources/network_subnet
#3.  Server (VM) x3
#  https://registry.terraform.io/providers/hetznercloud/hcloud/latest/docs/resources/server
#4.  ssh key x1

#1
resource "hcloud_network" "gr4-net" {
  name     = "my-net"
  ip_range = "10.0.0.0/8"
}

#2
resource "hcloud_network_subnet" "gr4-snet" {
  network_id   = hcloud_network.gr4-net.id
  type         = "cloud"
  network_zone = "eu-central"
  ip_range     = "10.0.0.0/8"
}

#3
# Create a new server running debian
resource "hcloud_server" "control-plane" {
  name        = "control-plane"
  image       = "ubuntu-24.04"
  server_type = "cx22"
  location = "hel1"
  keep_disk = "true"
}