#!/usr/bin/env sh

# Give existing instances up to two seconds to stop, then recover a stuck bar.
killall -q waybar
attempt=0
while pgrep -x waybar >/dev/null; do
    if [ "$attempt" -ge 20 ]; then
        killall -q -s KILL waybar
        break
    fi
    sleep 0.1
    attempt=$((attempt + 1))
done

exec waybar
