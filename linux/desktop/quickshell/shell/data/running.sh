#!/bin/sh
# What runs on this machine, for services/System.qml: kind|name|state|detail
set -u

units() { # kind, options for systemctl
  kind=$1
  shift
  timeout 3 systemctl "$@" list-units --type=service --state=running,failed --plain --no-legend --no-pager 2>/dev/null |
    awk -v kind="$kind" '{ name = $1; state = $4; $1 = $2 = $3 = $4 = ""; sub(/^ +/, ""); sub(/\.service$/, "", name); print kind "|" name "|" state "|" $0 }'
}
units service
units service --user

# Asking docker or libvirt would start them, so look whether they run first.
if systemctl is-active --quiet docker; then
  timeout 3 docker ps -a --format 'container|{{.Names}}|{{.State}}|{{.Image}}' 2>/dev/null
fi
if command -v podman >/dev/null; then
  timeout 3 podman ps -a --format 'container|{{.Names}}|{{.State}}|{{.Image}}' 2>/dev/null
fi
if systemctl is-active --quiet libvirtd || systemctl is-active --quiet virtqemud; then
  timeout 3 virsh -c qemu:///system list --all 2>/dev/null |
    awk 'NR > 2 && NF > 2 { name = $2; $1 = $2 = ""; sub(/^ +/, ""); print "vm|" name "|" $0 "|" }'
fi

# Each disk once, however often it is mounted
df -PT -x tmpfs -x devtmpfs -x efivarfs -x overlay -x squashfs 2>/dev/null |
  awk 'NR > 1 && !seen[$1]++ { print "disk|" $7 "|" $4 "|" $3 }'
