FROM jenkins/jenkins:lts-jdk17

USER root

# Add entrypoint script to import Java certs at boot
COPY docker-entrypoint.d/ /docker-entrypoint.d/
RUN chmod -R +x /docker-entrypoint.d

USER jenkins


