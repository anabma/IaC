# Docker Tools for local and pipeline

## (i)
___

### [.gitignore](.gitignore)
hide sensitive environment variables
___

### [docker-compose.yaml](docker-compose.yaml)
for localy-hosting control-plane instance
___

### [Dockerfile](Dockerfile)
docker-image for control-plane

#### (i)

##### [terraform instalation image](Dockerfile#L1)
- uses lightweight base image
- sets terraform working directory
- installs istallation tools
- gets terraform release
- installs terraform release
- gets terraform lint tool
- install terraform lint tool

##### [server image](Dockerfile#L12)
- uses lightweight base image
- copies installed terraform from *terraform installation image*
- copies installed terraform lint tool from *terraform installation image*
- sets predictable working directory
- installs data reading tool
- installs server configuration tools

___

### [template.env](template.env)
Unset environment variables for local

___