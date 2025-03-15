# Stage 1: Build the fast-cli application
FROM alpine:3.21 AS builder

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

# Verify the files in the directory to find the correct entry file
RUN ls -la /fast-cli

# Stage 2: Create a clean, final image
FROM alpine:3.21

# Install nodejs (required to run fast-cli)
RUN apk add --no-cache \
    nodejs

# Copy the built files from the builder stage
COPY --from=builder /fast-cli /fast-cli

# Set the working directory
WORKDIR /fast-cli

# Set the entrypoint to the fast-cli command
# Update the entrypoint based on the actual entry file found in the previous stage
ENTRYPOINT [ "node", "cli.js" ]

# Default command to run when container starts
CMD [ "--help" ]
