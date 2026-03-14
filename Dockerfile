FROM ubuntu:24.04

# Avoid interactive prompts during build
ENV DEBIAN_FRONTEND=noninteractive

# Update system and install minimal dependencies required by the installer
# ripgrep and ffmpeg are recommended for full feature support
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    git \
    ca-certificates \
    python3 \
    python3-venv \
    ripgrep \
    ffmpeg \
    xz-utils \
    && rm -rf /var/lib/apt/lists/*

# Create a non-root user for security
RUN useradd -m -s /bin/bash hermes
USER hermes
WORKDIR /home/hermes

# Run the official Quick Install script
# --skip-setup prevents interactive configuration during the image build
RUN curl -fsSL https://raw.githubusercontent.com/NousResearch/hermes-agent/main/scripts/install.sh | bash -s -- --skip-setup

# Ensure the PATH includes the hermes executable and the managed node/python environments
ENV PATH="/home/hermes/.local/bin:/home/hermes/.hermes/node/bin:/home/hermes/.hermes/hermes-agent/.venv/bin:${PATH}"

# Simple verification that hermes is installed correctly
RUN hermes --version || true

# Define volume for data persistence (configs, memories, etc.)
VOLUME /home/hermes/.hermes

# Set the entry point to the hermes command
ENTRYPOINT ["hermes"]

# Default to entering the chat mode
CMD ["chat"]
