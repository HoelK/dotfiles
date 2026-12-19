#!/bin/sh
# Waybar brightness module.
# Prints nothing when there is no backlight device, so Waybar hides the module.
# Usage: backlight.sh          -> print brightness for Waybar
#        backlight.sh up|down  -> change brightness by 5%

dev=$(ls /sys/class/backlight 2>/dev/null | head -n 1)
[ -n "$dev" ] || exit 0

dir=/sys/class/backlight/$dev
cur=$(cat "$dir/brightness")
max=$(cat "$dir/max_brightness")
step=$((max / 20)); [ "$step" -gt 0 ] || step=1

case $1 in
	up)   new=$((cur + step)); [ "$new" -gt "$max" ] && new=$max ;;
	down) new=$((cur - step)); [ "$new" -lt 1 ] && new=1 ;;
	*)    pct=$((cur * 100 / max))
	      printf '{"text": "%s", "percentage": %s}\n' "$pct" "$pct"
	      exit 0 ;;
esac

# Same method Waybar's built-in module uses (systemd-logind, no root needed)
busctl call org.freedesktop.login1 /org/freedesktop/login1/session/auto \
	org.freedesktop.login1.Session SetBrightness ssu backlight "$dev" "$new"
