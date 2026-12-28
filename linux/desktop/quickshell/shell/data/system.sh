#!/bin/sh
# Readings for services/System.qml, one block every second.
set -u

first() { for f in "$@"; do [ -r "$f" ] && { echo "$f"; return; }; done; }
# Name of a hardware monitor to its folder
hwmon() { for d in /sys/class/hwmon/hwmon*; do case " $* " in *" $(cat "$d/name") "*) echo "$d"; return ;; esac; done; }

cpu=$(hwmon k10temp coretemp zenpower cpu_thermal)
temp=$(first "$cpu/temp1_input" /sys/class/thermal/thermal_zone0/temp)
fan=$(first /sys/class/hwmon/hwmon*/fan1_input)
gpu=$(first /sys/class/drm/card*/device/gpu_busy_percent)
model=$(sed -n 's/^model name[^:]*: //p' /proc/cpuinfo | head -n 1)

echo "model $model"
while :; do
  grep '^cpu' /proc/stat
  sed -nE 's/^(MemTotal|MemFree|MemAvailable|Buffers|Cached|SReclaimable|Shmem|SwapTotal|SwapFree): *([0-9]+).*/\1 \2/p' /proc/meminfo
  echo "load $(cat /proc/loadavg)"
  echo "uptime $(cat /proc/uptime)"
  [ -n "$temp" ] && echo "temp $(cat "$temp" 2>/dev/null)"
  [ -n "$fan" ] && echo "fan $(cat "$fan" 2>/dev/null)"
  [ -n "$gpu" ] && echo "gpu $(cat "$gpu" 2>/dev/null) $(cat "${gpu%/*}/mem_info_vram_used" 2>/dev/null) $(cat "${gpu%/*}/mem_info_vram_total" 2>/dev/null)"
  awk '{ split(FILENAME, path, "/"); print "freq", substr(path[6], 4), $1 }' /sys/devices/system/cpu/cpu*/cpufreq/scaling_cur_freq 2>/dev/null
  for sensor in /sys/class/hwmon/hwmon*/temp*_input; do
    value=$(cat "$sensor" 2>/dev/null) || continue
    echo "sensor $value $(cat "${sensor%/*}/name") $(cat "${sensor%_input}_label" 2>/dev/null)"
  done
  # Real network cards only
  for card in /sys/class/net/*/device; do
    [ -e "$card" ] || continue
    s=${card%/device}/statistics
    echo "net $(cat "$s/rx_bytes") $(cat "$s/tx_bytes")"
  done
  echo ---
  sleep 1
done
