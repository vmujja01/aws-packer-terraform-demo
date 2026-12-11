#!/usr/bin/env bash
set -euo pipefail

if command -v dnf >/dev/null 2>&1; then
  dnf -y update
  dnf -y install nginx
elif command -v apt-get >/dev/null 2>&1; then
  export DEBIAN_FRONTEND=noninteractive
  apt-get update
  apt-get install -y nginx
else
  echo "Unsupported operating system: expected dnf or apt-get" >&2
  exit 1
fi

systemctl enable nginx
systemctl start nginx
nginx -t
systemctl is-active --quiet nginx
