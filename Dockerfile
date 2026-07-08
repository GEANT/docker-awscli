# Stage 1: Build stage
FROM debian:13-slim AS builder

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    python3-venv \
    && rm -rf /var/lib/apt/lists/*

RUN python3 -m venv /opt/aws-cli-venv \
    && /opt/aws-cli-venv/bin/pip install --no-cache-dir awscli \
    # Purge compilation tools and cache from the venv
    && /opt/aws-cli-venv/bin/pip uninstall -y pip setuptools wheel \
    # Remove bytecode artifacts
    && find /opt/aws-cli-venv -type d -name "__pycache__" -exec rm -rf {} +

# Stage 2: Final runtime stage
FROM debian:13-slim

# Force apt to drop translations, documentation, and system logs
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    python3 \
    python3-distutils \
    python3-lib2to3 \
    openssh-client \
    git \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && rm -rf /usr/share/doc /usr/share/man /usr/share/locale

# Copy the stripped virtual environment
COPY --from=builder /opt/aws-cli-venv /opt/aws-cli-venv

# Symlink the binary into the PATH
RUN ln -s /opt/aws-cli-venv/bin/aws /usr/local/bin/aws

CMD ["aws", "--version"]
