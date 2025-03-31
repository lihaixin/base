# Use the official multi-architecture Alpine Linux image as the base image
FROM --platform=$BUILDPLATFORM alpine:latest AS builder
ARG TARGETPLATFORM
# Install necessary packages
RUN apk add --no-cache \
    git \
    iptables \
    iproute2 \
    build-base \
    gcc

# Clone the repository
RUN git clone https://github.com/zfl9/ipt2socks /opt/ipt2socks

# Change working directory
WORKDIR /opt/ipt2socks

# Build the project
RUN case "$TARGETPLATFORM" in \
    "linux/amd64") make clean && make CC=gcc ;; \
    "linux/arm64") make clean && make CC=aarch64-linux-musl-gcc ;; \
    *) echo "unsupported platform: $TARGETPLATFORM" && exit 1 ;; \
    esac
    
# Use a minimal Alpine image for the final stage
FROM alpine:latest

# Install necessary runtime packages
RUN apk add --no-cache \
    iptables \
    iproute2

# Copy the built binaries from the builder stage
COPY --from=builder /opt/ipt2socks/ipt2socks /usr/local/bin/ipt2socks

# Define the entrypoint
ENTRYPOINT ["ipt2socks"]
