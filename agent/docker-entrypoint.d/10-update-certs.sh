#!/usr/bin/env sh
set -e

if [ -d "/usr/local/share/ca-certificates/custom" ]; then
  echo "Updating CA certificates from /usr/local/share/ca-certificates/custom"
  cp -r /usr/local/share/ca-certificates/custom/* /usr/local/share/ca-certificates/ || true
  update-ca-certificates || true
fi

