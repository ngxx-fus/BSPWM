#!/bin/sh
wid=$1
class=$2
if [ -z "$class" ]; then
    pid=$(xprop -id "$wid" _NET_WM_PID 2>/dev/null | awk '{print $3}')
    comm=$(cat "/proc/$pid/comm" 2>/dev/null)
    title=$(xprop -id "$wid" WM_NAME 2>/dev/null | cut -d'"' -f2)
    case "$comm:$title" in
        arke:*\ -\ Arke) ;;
        arke:*) echo "state=floating rectangle=950x650+0+0 center=on" ;;
    esac
fi
