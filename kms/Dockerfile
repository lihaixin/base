# Build stage
FROM alpine:3.21 AS builder
WORKDIR /build
RUN apk add --no-cache git build-base
RUN git clone --depth 1 https://github.com/Wind4/vlmcsd.git .
RUN make

# Final stage
FROM lihaixin/base:latest
LABEL maintainer="noreply@15099.net" \
      vendor="15099.net" \
      project="kms"

# Environment variables for base image behavior
# DOCKERID: The standard service identifier for independent images in this repository.
# Used by base entrypoint and bootstrap logic.
ENV DOCKERID=kms \
    TYPE=kms \
    TZ=Asia/Shanghai

# Expose the KMS port
EXPOSE 1688

# Copy the binary from the builder stage
COPY --from=builder /build/bin/vlmcsd /usr/bin/vlmcsd

# Default command using the base image entrypoint mechanism
# Note: CMD will be executed after the base entry logic
CMD ["vlmcsd", "-D", "-d", "-v"]
