#!/bin/bash
set -e

mkdir -p /var/run/sshd
/usr/sbin/sshd

echo "Starting OpenClaw..."

# 🔥 CHỈ dùng flag này
exec openclaw gateway run --force --allow-unconfigured

exec npm install -g @google/gemini-cli