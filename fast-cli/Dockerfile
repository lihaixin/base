# Stage 1: Build the fast-cli application
FROM alpine:3.16 AS builder

# Install necessary dependencies
RUN apk add --no-cache \
    git \
    nodejs \
    npm

# Clone the fast-cli repository
RUN git clone https://github.com/sindresorhus/fast-cli.git /fast-cli

# Change to the fast-cli directory
WORKDIR /fast-cli

# Install dependencies and build the application
RUN npm install

# Verify that cli.js exists
RUN ls -la /fast-cli/cli.js

# Stage 2: Create a clean, final image
FROM alpine:3.16

# Install nodejs (required to run fast-cli)
RUN apk add --no-cache \
    nodejs

# Copy the built files from the builder stage
COPY --from=builder /fast-cli /fast-cli

# Verify that files are copied correctly and cli.js exists
RUN ls -la /fast-cli/cli.js

# Set the working directory
WORKDIR /fast-cli

# Set the entrypoint to the fast-cli command
ENTRYPOINT [ "node", "cli.js" ]

# Default command to run when container starts
CMD [ "--help" ]
