#!/usr/bin/bash
vertical=$(curl -s "https://wallhaven.cc/api/v1/collections/knownblackaht/2347145" | jq -r '.data[].path' | shuf --random-source=/dev/urandom --head-count 1)
curl -sL "$vertical" | awww img -o HDMI-A-1 --transition-type none -

horizontal=$(curl -s "https://wallhaven.cc/api/v1/collections/knownblackaht/2347136" | jq -r '.data[].path' | shuf --random-source=/dev/urandom --head-count 2)
h_url1=$(echo "$horizontal" | sed -n 1p)
h_url2=$(echo "$horizontal" | sed -n 2p)
curl -sL $h_url1 | awww img -o eDP-1 --transition-type none -
curl -sL $h_url2 | awww img -o DP-1 --transition-type none -
