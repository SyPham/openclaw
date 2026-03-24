#!/bin/sh
set -e
mkdir -p /var/run/sshd
# Daemon mode (background); gateway stays foreground as PID 1
/usr/sbin/sshd
exec openclaw gateway run --force
