FROM jenkins/inbound-agent:latest-jdk17

USER root

# Install Docker CLI and common build tools
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       ca-certificates curl git jq unzip zip \
    && curl -fsSL https://download.docker.com/linux/debian/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/debian $(. /etc/os-release && echo $VERSION_CODENAME) stable" > /etc/apt/sources.list.d/docker.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends docker-ce-cli \
    && rm -rf /var/lib/apt/lists/*

# External CA certs support: mount into /usr/local/share/ca-certificates/custom
COPY docker-entrypoint.d/ /docker-entrypoint.d/
RUN chmod -R +x /docker-entrypoint.d

# Add wrapper entrypoint to update certs then start agent as jenkins
COPY docker-entrypoint.d/00-agent-entrypoint.sh /usr/local/bin/agent-entrypoint.sh
RUN chmod +x /usr/local/bin/agent-entrypoint.sh

ENV DOCKER_HOST=tcp://dind:2375

ENTRYPOINT ["/usr/local/bin/agent-entrypoint.sh"]


