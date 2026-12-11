#*********************************************************************
#   Copyright 2019 Regents of the University of California
#   All rights reserved
#*********************************************************************

FROM public.ecr.aws/docker/library/ruby:3.4 as build

RUN apt-get update -y && \
    apt-get install -y libarchive-tools zip jq yq && \
    apt-get -y upgrade

RUN gem install bundler

WORKDIR /app

COPY Gemfile* ./

RUN bundle install

COPY . .

FROM public.ecr.aws/docker/library/ruby:3.4

RUN apt-get update -y && \
    apt-get install -y zip jq yq && \
    apt-get -y upgrade

WORKDIR /app
COPY --from=build /usr/local/bundle /usr/local/bundle
COPY --from=build /app /app

# https://serverfault.com/questions/683605/docker-container-time-timezone-will-not-reflect-changes
ENV TZ=America/Los_Angeles
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

RUN curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip" && \
    unzip awscliv2.zip && \
    ./aws/install && \
    rm -rf awscliv2.zip aws

# CMD ["bundle", "exec", "rspec", "/spec/test/demo_spec.rb:33"]
CMD ["bundle", "exec", "rspec", "/app/spec/test"]
