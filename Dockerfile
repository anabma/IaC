FROM alpine:latest AS build
WORKDIR /terraform
RUN apk add wget zip jq
RUN wget "https://releases.hashicorp.com/terraform/1.12.2/terraform_1.12.2_linux_amd64.zip"
RUN unzip terraform_1.12.2_linux_amd64.zip


FROM alpine:latest
COPY --from=build /terraform/terraform /usr/bin/terraform
#CMD [ "sleep", "infinity" ]
#COPY main /main
