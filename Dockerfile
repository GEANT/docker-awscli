FROM docker:latest

RUN apk update \
  && apk add --no-cache \
    aws-cli \
    openssh-client \
  && rm -rf /var/cache/apk/*
