FROM python:3.12-slim-bookworm

# Install Node.js 24
RUN apt-get update && apt-get install -y curl ca-certificates gnupg \
    && curl -fsSL https://deb.nodesource.com/setup_24.x | bash - \
    && apt-get install -y nodejs \
    && rm -rf /var/lib/apt/lists/*

# Install Claude Code CLI (for login)
RUN npm install -g @anthropic-ai/claude-code

# Install both ACP versions
RUN npm install -g @zed-industries/claude-code-acp@0.6.0
RUN npm install -g --prefix /opt/acp-061 @zed-industries/claude-code-acp@0.6.1

# Copy test files
COPY test_acp.py /test_acp.py
COPY test.sh /test.sh
RUN chmod +x /test.sh

WORKDIR /workspace

CMD ["/bin/bash"]
