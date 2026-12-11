#!/usr/bin/env bash
# Polls local Syncthing API, outputs single-line JSON for a Waybar custom module.
# Fails LOUD: if the key is missing or the API rejects/ignores us, it shows the
# error/offline icon instead of pretending everything is idle.

API="https://127.0.0.1:8384"
KEYFILE="$HOME/.config/waybar/scripts/.syncthing-key"

emit() {
  # emit <icon> <class> <tooltip>
  # Escapes backslashes, double-quotes, and newlines so the JSON is always valid.
  local text="$1" class="$2" tip="$3"
  tip="${tip//\\/\\\\}"   # backslash first
  tip="${tip//\"/\\\"}"   # then double-quotes
  tip="${tip//$'\n'/\\n}" # then real newlines -> literal \n
  printf '{"text":"%s","class":"%s","tooltip":"%s"}\n' "$text" "$class" "$tip"
}

# --- Key must exist and be readable, or we fail loud --------------------------
if [ ! -r "$KEYFILE" ]; then
  emit "󰅙" "syncthing-error" "Cannot read API key file"
  exit 0
fi
KEY="$(cat "$KEYFILE")"
if [ -z "$KEY" ]; then
  emit "󰅙" "syncthing-error" "API key file is empty"
  exit 0
fi
HDR="X-API-Key: $KEY"

# --- Connections call: capture body AND http status separately ---------------
resp="$(curl -sk -H "$HDR" -w '\n%{http_code}' "$API/rest/system/connections")"
code="$(printf '%s' "$resp" | tail -n1)"
conns="$(printf '%s' "$resp" | sed '$d')"

if [ -z "$code" ] || [ "$code" = "000" ]; then
  emit "󰅙" "syncthing-offline" "Syncthing not responding"
  exit 0
fi
if [ "$code" != "200" ]; then
  emit "󰅙" "syncthing-error" "API error (HTTP $code) - check key"
  exit 0
fi

config="$(curl -sk -H "$HDR" "$API/rest/config")"

# Peer count: the API only lists remote devices, so no self entry to subtract
peers="$(printf '%s' "$conns" | grep -c '"connected": true')"

# Walk folders, check each state
folder_ids="$(printf '%s' "$config" | grep -oP '"id": "\K[^"]+')"
syncing=0
errored=0
folders=0
synced=1 # cleared as soon as one folder is not idle or still needs items
tooltip="Peers connected: $peers"

while read -r fid; do
  [ -z "$fid" ] && continue
  st="$(curl -sk -H "$HDR" "$API/rest/db/status?folder=$fid")"
  state="$(printf '%s' "$st" | grep -oP '"state": "\K[^"]+' | head -n1)"
  [ -z "$state" ] && state="unknown"
  need="$(printf '%s' "$st" | grep -oP '"needTotalItems": \K\d+' | head -n1)"
  folders=$((folders + 1))
  if [ "$state" != "idle" ] || [ "$need" != "0" ]; then synced=0; fi
  case "$state" in
    syncing) syncing=1 ;;
    error)   errored=1 ;;
  esac
  tooltip="$tooltip"$'\n'"$fid: $state"
done <<< "$folder_ids"

if [ "$errored" -eq 1 ]; then
  emit "󰅙" "syncthing-error" "$tooltip"
elif [ "$syncing" -eq 1 ]; then
  emit "󰓦" "syncthing-syncing" "$tooltip"
elif [ "$synced" -eq 1 ] && [ "$folders" -gt 0 ] && [ "$peers" -gt 0 ]; then
  emit "󰅠" "syncthing-synced" "$tooltip"
else
  emit "󰴽" "syncthing-idle" "$tooltip"
fi
