# Infrastructure as Code, terraform files

## (i)
___

### [.gitignore](.gitignore)
Hide sensitive terraform variables
Ignore generated terraform variables
___

### [cloud-init.yaml](cloud-init.yaml)
Control-plane inital configuration

#### (i)
##### [configure users](cloud-init.yaml#L3)
- set name
- set administrative status
- set remote accsess lock

##### [configure remote](cloud-init.yaml#L47)
- allowlist administrative users

___

### [dns.tf](dns.tf)
terraform dns configuration with technitium

#### (i)
- ensures terraform version
- imports variables
- sets provider

##### [resource "dns_a_record_set" "worker-node-dns"](dns.tf#L31)
- request bind of workernode ip to dns

##### [resource "dns_a_record_set" "control-plane-dns"](dns.tf#L40)
- request bind of server ip to dns for each server

___

### [main.tf](main.tf)
terraform configuration

#### (i)
- ensures terraform version
- ensures providers
- imports variables

##### [resource "hcloud_network" "Grp4k8s-net"](main.tf#L51)
- requests hetzner network
- predictable name

##### [resource "hcloud_network_subnet" "Grp4k8s-subnet"](main.tf#L57)
- requests hetzner network subnet

##### [resource "hcloud_server" "Grp4control-plane-node"](main.tf#L65)
- requests hetzner servers
- amount of 3
- uses *cloud-init.yaml* as configuration

##### [resource "hcloud_server_network" "control-plane-srv-net"](main.tf#L78)
- requests server-network binding

##### [resource "local_file" "ansible_inventory"](main.tf#L86)
- requests generation of *CMT/ansible-inventory.yaml* from the *CMT/ansible-inventory.tmpl* template using the server values (*resource "hcloud_server" "Grp4control-plane-node"*)

##### [output "control-plane-ips"](main.tf#L98)
- outputs values of server ips

##### [output "inventory"](main.tf#L102)
- outputs server values name and ip

___

### [template.tfvars](template.tfvars)
Unset terraform variables for local

___
