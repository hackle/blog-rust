#!/usr/bin/env buildah bud --layers=true -t lambda_builder

FROM amazonlinux:2023

# Setup build environment
RUN mkdir -p /build/src && \
    dnf upgrade -y && \
# Add required packages
    dnf install -y awscli gcc openssl-devel tree zip && \
# Install rust with rustup
    curl -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal

# Build environment setting
WORKDIR /build

ENV PATH=/root/.cargo/bin:/usr/sbin:/usr/bin:/sbin:/bin

CMD cargo build --release --target-dir target_lambda && \
  size target_lambda/release/bootstrap && \
  ldd  target_lambda/release/bootstrap && \
  cd target_lambda/release && \
  cp -r ../../templates ./templates && \
  cp -r ../../static ./static && \
  cp -r ../../raw ./raw && \
  cp -r ../../Rocket.toml ./Rocket.toml && \
  zip -9 -r ./deploy.zip bootstrap static raw templates Rocket.toml && \
  cp deploy.zip /build/deploy.zip
