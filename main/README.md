# Infrastructure as Code, terraform files

## (i)
======

### .gitignore
Hide sensitive terraform variables
Ignore generated terraform variables
------

### cloud-init.yaml
Control-plane inital configuration

#### (i)
##### configure users
- set name
- set administrative status
- set remote accsess lock

##### configure remote
- allowlist administrative users

------

### dns.tf
terraform dns configuration with technitium

#### (i)
- ensures terraform version
- imports variables
- sets provider

##### resource "dns_a_record_set" "worker-node-dns"
- request bind of workernode ip to dns

##### resource "dns_a_record_set" "control-plane-dns"
- request bind of server ip to dns for each server

------

### main.tf
terraform configuration

#### (i)
- ensures terraform version
- ensures providers
- imports variables

##### resource "hcloud_network" "Grp4k8s-net"
- requests hetzner network
- predictable name

##### resource "hcloud_network_subnet" "Grp4k8s-subnet"
- requests hetzner network subnet

##### resource "hcloud_server" "Grp4control-plane-node"
- requests hetzner servers
- amount of 3
- uses *cloud-init.yaml* as configuration

##### resource "hcloud_server_network" "control-plane-srv-net"
- requests server-network binding

##### resource "local_file" "ansible_inventory"
- requests generation of *CMT/ansible-inventory.yaml* from the *CMT/ansible-inventory.tmpl* template using the server values (*resource "hcloud_server" "Grp4control-plane-node"*)

##### output "control-plane-ips"
- outputs values of server ips

##### output "inventory"
- outputs server values name and ip


------

### template.tfvars
Unset terraform variables for local
