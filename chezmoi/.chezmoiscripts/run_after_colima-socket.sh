#!/bin/sh
set -eu

docker_socket="$HOME/.colima/default/docker.sock"

if [ -e /var/run/docker.sock ] || [ -L /var/run/docker.sock ]; then
  echo "✅ Docker socket already exists at /var/run/docker.sock for Testcontainers."
  exit 0
fi

if [ ! -S "$docker_socket" ]; then
  echo "⚠️ Colima Docker socket not found: $docker_socket" >&2
  exit 1
fi

echo "🔗 Linking Colima Docker socket for Testcontainers ..."
sudo ln -sf "$docker_socket" /var/run/docker.sock
echo "✅ Docker socket is available at /var/run/docker.sock for Testcontainers."
