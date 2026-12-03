#!/usr/bin/bash
pkill mpvpaper
wallpapers=$(ls $HOME/.live_wallpaper/ | shuf | tr "\n" "^")

wp1=$(echo "$wallpapers" | awk -F\^ '{print $1}')
wp2=$(echo "$wallpapers" | awk -F\^ '{print $2}')
wp3=$(echo "$wallpapers" | awk -F\^ '{print $3}')

mpvpaper --fork -p -o "no-audio --hwdec=vaapi vo=gpu-next profile=fast loop panscan=1.0" 'Chimei Innolux Corporation 0x1621 ' "$HOME/.live_wallpaper/$wp1"
mpvpaper --fork -p DP-1 -o "no-audio --hwdec=vaapi vo=gpu-next profile=fast loop" "$HOME/.live_wallpaper/$wp2"
mpvpaper --fork -p HDMI-A-1 -o "no-audio --hwdec=vaapi vo=gpu-next profile=fast loop" "$HOME/.live_wallpaper/$wp3"
