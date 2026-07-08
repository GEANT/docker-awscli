# Stage 1: Build stage
FROM alpine:3.24 AS builder

RUN apk add --no-cache \
    python3 \
    py3-pip

RUN python3 -m venv /opt/aws-cli-venv \
    && /opt/aws-cli-venv/bin/pip install --no-cache-dir awscli

# Stage 2: Final runtime stage
FROM alpine:3.24

RUN apk add --no-cache \
    python3 \
    openssh-client \
    git

# Copy the pre-compiled virtual environment
COPY --from=builder /opt/aws-cli-venv /opt/aws-cli-venv

# Symlink the binary into the PATH
RUN ln -s /opt/aws-cli-venv/bin/aws /usr/local/bin/aws

CMD ["aws", "--version"]
