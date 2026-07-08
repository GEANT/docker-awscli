# Stage 1: Build stage
FROM debian:13-slim AS builder

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    python3-venv \
    && rm -rf /var/lib/apt/lists/*

RUN python3 -m venv /opt/aws-cli-venv \
    && /opt/aws-cli-venv/bin/pip install --no-cache-dir awscli \
    mkdocs mkdocs-material mkdocs-git-revision-date-plugin mkdocs-macros-plugin \
    # Remove bytecode artifacts
    && find /opt/aws-cli-venv -type d -name "__pycache__" -exec rm -rf {} +

# Stage 2: Final runtime stage
FROM debian:13-slim

# Set the environment variable globally for all processes in this container
ENV PATH="/opt/aws-cli-venv/bin:$PATH"

# Force apt to drop translations, documentation, and system logs
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    python3-venv \
    openssh-client \
    git \
    rsync \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Copy the stripped virtual environment
COPY --from=builder /opt/aws-cli-venv /opt/aws-cli-venv

CMD ["aws", "--version"]
