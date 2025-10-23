# Docker Tools for local and pipeline

## (i)
======

### .gitignore
hide sensitive environment variables
------

### docker-compose.yaml
for localy-hosting control-plane instance
------

### Dockerfile
docker-image for control-plane

#### (i)

##### terraform instalation image
- uses lightweight base image
- sets terraform working directory
- installs istallation tools
- gets terraform release
- installs terraform release
- gets terraform lint tool
- install terraform lint tool

##### server image
- uses lightweight base image
- copies installed terraform from *terraform installation image*
- copies installed terraform lint tool from *terraform installation image*
- sets predictable working directory
- installs data reading tool
- installs server configuration tools

------

### template.env
Unset environment variables for local