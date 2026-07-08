# Stage 1: Build stage
FROM debian:13-slim AS builder

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    python3-venv \
    && rm -rf /var/lib/apt/lists/*

RUN python3 -m venv /opt/aws-cli-venv \
    && /opt/aws-cli-venv/bin/pip install --no-cache-dir awscli

# Stage 2: Final runtime stage
FROM debian:13-slim

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    python3-minimal \
    openssh-client \
    git \
    && rm -rf /var/lib/apt/lists/*

# Copy the pre-compiled virtual environment
COPY --from=builder /opt/aws-cli-venv /opt/aws-cli-venv

# Symlink the binary into the PATH
RUN ln -s /opt/aws-cli-venv/bin/aws /usr/local/bin/aws

CMD ["aws", "--version"]
