#*********************************************************************
#   Copyright 2019 Regents of the University of California
#   All rights reserved
#*********************************************************************

FROM public.ecr.aws/lambda/ruby:3.4 AS build

RUN dnf clean all && \
    dnf -y update && \
    dnf -y install git gcc-c++ make tar xz zip jq yq && \
    dnf -y upgrade

WORKDIR /app

COPY . /app

RUN bundle install

FROM public.ecr.aws/lambda/ruby:3.4

RUN dnf clean all && \
    dnf -y update && \
    dnf -y install zip jq yq && \
    dnf -y upgrade

WORKDIR /app

COPY --from=build /app /app

# https://serverfault.com/questions/683605/docker-container-time-timezone-will-not-reflect-changes
ENV TZ=America/Los_Angeles
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone
ENV NO_PROXY=chrome,localhost,127.0.0.1

RUN curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip" && \
    unzip awscliv2.zip && \
    ./aws/install && \
    rm -rf awscliv2.zip aws

# CMD ["bundle", "exec", "rspec", "/spec/test/demo_spec.rb:33"]
ENTRYPOINT ["bundle", "exec", "rspec", "/app/spec/test"]
