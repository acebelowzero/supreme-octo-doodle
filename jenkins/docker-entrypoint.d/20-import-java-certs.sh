#!/usr/bin/env bash
set -euo pipefail

JAVA_HOME_DIR="${JAVA_HOME:-}"
if [ -z "${JAVA_HOME_DIR}" ]; then
  JAVA_HOME_DIR=$(java -XshowSettings:properties -version 2>&1 | awk -F'= ' '/java.home/ {print $2}')
fi
KEYSTORE_PATH="${JAVA_HOME_DIR%/}/lib/security/cacerts"
STOREPASS="${JAVA_KEYSTORE_PASSWORD:-changeit}"

CERT_DIR="/usr/local/share/jenkins/java-certs"
if [ -d "$CERT_DIR" ]; then
  echo "[controller] Importing Java certs into $KEYSTORE_PATH"
  shopt -s nullglob
  for cert in "$CERT_DIR"/*.crt "$CERT_DIR"/*.cer "$CERT_DIR"/*.pem; do
    [ -e "$cert" ] || continue
    alias_name=$(basename "$cert" | sed 's/\.[^.]*$//')
    if keytool -list -keystore "$KEYSTORE_PATH" -storepass "$STOREPASS" -alias "$alias_name" >/dev/null 2>&1; then
      echo "[controller] Alias $alias_name already present, skipping"
    else
      echo "[controller] Importing $cert as alias $alias_name"
      keytool -importcert -noprompt -trustcacerts -keystore "$KEYSTORE_PATH" -storepass "$STOREPASS" -alias "$alias_name" -file "$cert" || {
        echo "[controller] Failed to import $cert" >&2
      }
    fi
  done
  shopt -u nullglob
fi

