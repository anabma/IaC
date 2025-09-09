FROM alpine:latest AS build
WORKDIR /terraform
RUN apk add wget zip jq
RUN wget "https://releases.hashicorp.com/terraform/1.12.2/terraform_1.13.1_linux_amd64.zip"
RUN unzip terraform_1.12.2_linux_amd64.zip
#RUN wget "https://releases.hashicorp.com/terraform/1.13.1/terraform_1.13.1_linux_amd64.zip"
#RUN unzip terraform_1.13.1_linux_amd64.zip
RUN wget https://github.com/terraform-linters/tflint/releases/download/v0.58.1/tflint_linux_amd64.zip
RUN unzip tflint_linux_amd64.zip


FROM alpine:latest
COPY --from=build /terraform/terraform /usr/bin/terraform
COPY --from=build /terraform/tflint /usr/bin/tflint
WORKDIR /main
RUN apk add jq
RUN apk add ansible
RUN apk add openssh-client
#CMD [ "sleep", "infinity" ]
#COPY main /main
