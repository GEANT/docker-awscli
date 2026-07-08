FROM debian:13-slim

# Install Python, virtual environment tools, and minimal runtime tools
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    python3-venv \
    openssh-client \
    git \
    && rm -rf /var/lib/apt/lists/*

# Create virtual environment and install specific AWS CLI v1 version
RUN python3 -m venv /opt/aws-cli-venv \
    && /opt/aws-cli-venv/bin/pip install --no-cache-dir awscli

# Symlink the binary into the PATH
RUN ln -s /opt/aws-cli-venv/bin/aws /usr/local/bin/aws

CMD ["aws", "--version"]
