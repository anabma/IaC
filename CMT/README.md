# Configuration Management Tools for pipeline

## (i)
___

### [inventory.tmpl](inventory.tmpl)
Generated ansible inventory, to handle changing ips
___

### [inventory.yaml](inventory.yaml) (PLACEHOLDER)
Ansible inventory placeholder 
___

### [ - playbook-argo.yaml (DEPRICATED) - ]
Ansible argoCD specific execution

to handel automatic and manual pipeline trigger

### [playbook.yaml](playbook.yaml)
Ansible server configuration
___

#### (i)

##### [ping_pong](playbook.yaml#L2)
 - ensure access to remote hosts

##### [k3s deploy mk1](playbook.yaml#L9)
 - join server 1 to cluster

##### [k3s deploy step2](playbook.yaml#L17)
 - join servers 2,3 in clustter

##### [Join worker node](playbook.yaml#L25)
 - join worker node in cluster

##### [k3s config](playbook.yaml#L33)
 - ensure remote access
 - get kubeconfig

 ##### [install helm](playbook.yaml#L53)
 - install helm

 ##### [Install SealedSecrets with Helm](playbook.yaml#L65)
 - install SealedSecrets
 - configure SealedSecrets

 ##### [Monitoring](playbook.yaml#L87)
 - monitoring namespace
 - install prometheus
 - wait for prometheus pods
 - install loki stack and promtail
 - install grafana with discord alerts
 - wait for grafana 
 - get nodeports
 - check grafana for monitoring, logs and discord for alerts
 
 ##### [ArgoCD kubectl setup](playbook.yaml#L286)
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