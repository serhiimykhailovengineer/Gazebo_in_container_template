#!/usr/bin/env bash
# Virtual desktop for the GUI applications of the other services.
#   Xvfb       virtual X display :1 (socket in the shared volume /tmp/.X11-unix)
#   fluxbox    window manager (move and resize windows)
#   x11vnc     VNC server on port 5901
#   websockify noVNC web client on port 6080 (http://localhost:6080/vnc.html)
#
# Environment variables:
#   DESKTOP_RESOLUTION  Default: 1920x1080
#   VNC_PASSWORD        Empty = no password (the ports are published on localhost only).

set -euo pipefail

DISPLAY_NUM=1
RESOLUTION="${DESKTOP_RESOLUTION:-1920x1080}"
export DISPLAY=":${DISPLAY_NUM}"

# Remove the files of an earlier run.
rm -f "/tmp/.X${DISPLAY_NUM}-lock" "/tmp/.X11-unix/X${DISPLAY_NUM}"
mkdir -p /tmp/.X11-unix
chmod 1777 /tmp/.X11-unix

PIDS=()
cleanup() { for pid in "${PIDS[@]}"; do kill "$pid" 2>/dev/null || true; done; }
trap cleanup EXIT INT TERM

# -ac: no access control. The other containers connect through the shared socket.
Xvfb "$DISPLAY" -screen 0 "${RESOLUTION}x24" -ac -nolisten tcp +extension GLX &
PIDS+=($!)

for _ in $(seq 1 50); do
    [[ -S "/tmp/.X11-unix/X${DISPLAY_NUM}" ]] && break
    sleep 0.2
done

fluxbox >/dev/null 2>&1 &
PIDS+=($!)

VNC_AUTH=(-nopw)
if [[ -n "${VNC_PASSWORD:-}" ]]; then
    x11vnc -storepasswd "$VNC_PASSWORD" /tmp/vncpass >/dev/null
    VNC_AUTH=(-rfbauth /tmp/vncpass)
fi
x11vnc -display "$DISPLAY" -localhost -forever -shared -quiet -rfbport 5901 "${VNC_AUTH[@]}" &
PIDS+=($!)

websockify --web /usr/share/novnc 6080 127.0.0.1:5901 >/dev/null 2>&1 &
PIDS+=($!)

rviz2 -d /opt/ros/jazzy/share/nav2_bringup/rviz/nav2_default_view.rviz \
    --ros-args -p use_sim_time:=true &
PIDS+=($!)
# Wait for Fluxbox to manage the main window after RViz restores its saved geometry.
for _ in {1..150}; do
    if wmctrl -r ' - RViz' -b add,maximized_vert,maximized_horz 2>/dev/null; then
        break
    fi
    sleep 0.2
done
wait -n
