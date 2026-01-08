FROM alpine:3.23

# Required packages
RUN apk add --no-cache \
    curl \
    ca-certificates \
    bash

# Set working directory
WORKDIR /root

# Install kiro-cli
RUN curl -fsSL https://cli.kiro.dev/install | bash

# Add kiro-cli to PATH (installs to .local/bin)
ENV PATH="/root/.local/bin:$PATH"

# Verify kiro-cli is accessible
RUN which kiro-cli && kiro-cli --version

# Default command
ENTRYPOINT ["kiro-cli"]
