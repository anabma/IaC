# Configuration Management Tools for pipeline

## (i)
___

### [inventory.tmpl](inventory.tmpl)
Generated ansible inventory, to handle changing ips
___

### [inventory.yaml](inventory.yaml) (PLACEHOLDER)
Ansible inventory placeholder 
___

{ - ### playbook-argo.yaml (DEPRICATED) - }
Ansible argoCD specific execution

to handel automatic and manual pipeline trigger

### [playbook.yaml](playbook.yaml)
Ansible server configuration
___

#### (i)

##### [ping_pong](playbook.yaml#L)
 - ensure access to remote hosts

##### [k3s deploy mk1](playbook.yaml#L)
 - join server 1 to cluster

##### [k3s deploy step2](playbook.yaml#L)
 - join servers 2,3 in clustter

##### [Join worker node](playbook.yaml#L)
 - join worker node in cluster

##### [k3s config](playbook.yaml#L)
 - ensure remote access
 - get kubeconfig

 ##### [install helm](playbook.yaml#L)
 - install helm

 ##### [Install SealedSecrets with Helm](playbook.yaml#L)
 - install SealedSecrets
 - configure SealedSecrets

 ##### [ArgoCD kubectl setup](playbook.yaml#L)
 - argocd namespace
 - install argocd
 - argocd install confirmation file
 - wait for argocd deployments ready
 - install argocd command line interface
 - local port forward argocd service
 - wait for *local port forward argocd service* ready
 - generate argocd password
 - log in to argocd
 - create argocd app
 - get argocd app status 
 - sync argocd app
 - get argocd app status 

___