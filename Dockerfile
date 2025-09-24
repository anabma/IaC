FROM alpine:latest AS build
WORKDIR /terraform
<<<<<<< HEAD
RUN apk --no-cache add wget zip
RUN wget "https://releases.hashicorp.com/terraform/1.12.2/terraform_1.12.2_linux_amd64.zip"
RUN unzip terraform_1.12.2_linux_amd64.zip

FROM alpine:latest
COPY --from=build /terraform/terraform /usr/bin/terraform
RUN apk --no-cache add jq
RUN apk --no-cache add ansible 
RUN apk --no-cache add openssh-client
=======
RUN apk add wget zip jq
RUN wget "https://releases.hashicorp.com/terraform/1.12.2/terraform_1.12.2_linux_amd64.zip"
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
>>>>>>> 49152b583341ae398b93209affa95e9d7e369ca8
#CMD [ "sleep", "infinity" ]
#COPY main /main
