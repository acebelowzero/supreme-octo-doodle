#!/usr/bin/env bash
set -euo pipefail

if [ -d "/usr/local/share/ca-certificates/custom" ]; then
  echo "[agent] Updating CA certificates from /usr/local/share/ca-certificates/custom"
  cp -r /usr/local/share/ca-certificates/custom/* /usr/local/share/ca-certificates/ || true
  update-ca-certificates || true
fi

if [ "$(id -u)" = "0" ]; then
  exec su -s /bin/bash -c "/usr/local/bin/jenkins-agent" jenkins
else
  exec /usr/local/bin/jenkins-agent
fi

