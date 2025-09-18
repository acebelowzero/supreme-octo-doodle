## Jenkins with Docker-in-Docker on Windows (Docker Desktop)

This stack runs a Jenkins controller and a shared Docker-in-Docker (DinD) daemon on the same Windows host. Jenkins home is persisted to `C:/ProgramData/Jenkins/JenkinsData`.

### Prerequisites
- Windows 10/11/Server with Docker Desktop (or Mirantis Docker Engine)
- Enable: Use Linux containers
- Ensure the Windows path `C:/ProgramData/Jenkins/JenkinsData` exists and is writable

### First-time setup
1. Create the data directory on Windows:
   - Open PowerShell as Administrator:
     ```powershell
     New-Item -ItemType Directory -Force -Path C:\ProgramData\Jenkins\JenkinsData | Out-Null
     ```
2. Copy `.env.example` to `.env` and adjust if needed:
   ```bash
   cp .env.example .env
   ```
3. Build the custom images (controller and agent):
   ```bash
   docker compose build
   ```
4. Start the stack:
   ```bash
   docker compose up -d
   ```
5. Access Jenkins: `http://localhost:8080`
   - Admin user comes from `.env` (`JENKINS_ADMIN_ID` / `JENKINS_ADMIN_PASSWORD`).

### Notes
- DinD is exposed internally and on `localhost:2375` without TLS for simplicity. Do not expose this port beyond your machine.
- Agents launched by the Docker Cloud template will connect over JNLP and have `docker` CLI preinstalled. They talk to the shared `dind` via `DOCKER_HOST=tcp://dind:2375`.
- To add custom CA certs for outbound HTTPS in agents, mount files into the agent at runtime or bake them into the `agent/Dockerfile`. The image runs `/usr/local/bin/agent-entrypoint.sh` which updates CA certs from `/usr/local/share/ca-certificates/custom` if present.

### Importing certificates into Java keystore (controller and agent)
Place your `.crt/.cer/.pem` files in `./certs/java`. On startup:
- Controller imports them into its Java `cacerts` via script in `jenkins/docker-entrypoint.d/20-import-java-certs.sh`.
- Agent imports them via `agent/docker-entrypoint.d/20-import-java-certs.sh`.
Defaults use keystore password `changeit`. To override, set env `JAVA_KEYSTORE_PASSWORD` on the respective service.

### Customizing the agent
Edit `agent/Dockerfile` and add any dependencies (e.g., Node, Python, AWS CLI). Example snippet to add Node 20:
```dockerfile
RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
  && apt-get install -y nodejs \
  && npm -v && node -v
```

Rebuild the image:
```bash
docker compose build agent && docker compose up -d
```

### Jenkins Configuration as Code
Jenkins is configured via `jenkins/casc/jenkins.yaml`:
- Disables setup wizard and bootstraps an admin user
- Registers a Docker Cloud named `dind` pointing to `tcp://dind:2375`
- Uses `jenkins-custom-agent:latest` as the template image

### Data persistence
Controller home is bind-mounted from Windows: `C:/ProgramData/Jenkins/JenkinsData -> /var/jenkins_home`. Back up that directory to save jobs/config/history.

### Stop and remove
```bash
docker compose down
```

### Troubleshooting
- If the controller cannot reach `dind`, ensure the `jenkins` network exists and `dind` is healthy:
  ```bash
  docker ps
  docker logs jenkins-dind | tail -n 200
  ```
- If plugins are slow to install, they’ll be installed on first boot via `plugins.txt` and the Groovy init script; wait until Jenkins finishes restarting.

