#!/bin/sh
# What runs on this machine, for services/System.qml: kind|name|state|details…
set -u

units() { # system or user
  timeout 3 systemctl "--$1" list-units --type=service --state=running,failed --plain --no-legend --no-pager 2>/dev/null |
    awk -v scope="$1" '{ name = $1; state = $4; $1 = $2 = $3 = $4 = ""; sub(/^ +/, ""); sub(/\.service$/, "", name); print "service|" name "|" state "|" scope "|" $0 }'
}
units system
units user

# Asking docker or the system's libvirt would start them, so look whether they
# run first.
containers() {
  timeout 3 "$1" ps -a --format "container|{{.Names}}|{{.State}}|$1|{{.Image}}|{{.Status}}|{{.Ports}}" 2>/dev/null
}
systemctl is-active --quiet docker && containers docker
command -v podman >/dev/null && containers podman

machines() {
  timeout 3 virsh -c "$1" list --all --name 2>/dev/null | while read -r name; do
    [ -n "$name" ] || continue
    timeout 3 virsh -c "$1" dominfo "$name" 2>/dev/null | awk -F': +' -v name="$name" -v uri="$1" '
      { v[$1] = $2 }
      END { print "vm|" name "|" v["State"] "|" uri "|" v["CPU(s)"] "|" v["Max memory"] + 0 "|" v["CPU time"] + 0 }'
  done
}
if systemctl is-active --quiet libvirtd || systemctl is-active --quiet virtqemud; then
  machines qemu:///system
fi
# The libvirt of the user, but only if there are machines in it.
for definition in "${XDG_CONFIG_HOME:-$HOME/.config}"/libvirt/qemu/*.xml; do
  [ -e "$definition" ] && machines qemu:///session
  break
done

# Each disk once, however often it is mounted
df -PT -x tmpfs -x devtmpfs -x efivarfs -x overlay -x squashfs 2>/dev/null |
  awk 'NR > 1 && !seen[$1]++ { print "disk|" $7 "|" $4 "|" $3 "|" $2 "|" $1 }'

ip -br addr 2>/dev/null | awk '$1 != "lo" { name = $1; state = $2; $1 = $2 = ""; sub(/^ +/, ""); print "network|" name "|" state "|" $0 }'

for battery in /sys/class/power_supply/BAT*; do
  [ -r "$battery/cycle_count" ] && echo "cycles|$(cat "$battery/cycle_count")"
  break
done
exit 0
