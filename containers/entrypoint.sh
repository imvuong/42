#!/bin/bash

# Kill any existing VNC server on display :1 (in case of container restart)
/opt/TurboVNC/bin/vncserver -kill :1 >/dev/null 2>&1 || true

# Start VNC server on display :1
/opt/TurboVNC/bin/vncserver :1 -securitytypes tlsnone,x509none,none

# Wait for the X server to be ready
# Check if the display is accessible by trying to connect to it
if command -v xdpyinfo >/dev/null 2>&1; then
    max_attempts=30
    attempt=0
    while [ $attempt -lt $max_attempts ]; do
        if DISPLAY=:1 xdpyinfo >/dev/null 2>&1; then
            echo "VNC display :1 is ready"
            break
        fi
        attempt=$((attempt + 1))
        sleep 1
    done

    if [ $attempt -eq $max_attempts ]; then
        echo "Warning: VNC display :1 may not be fully ready, continuing anyway..."
    fi
else
    # If xdpyinfo is not available, wait a fixed amount of time
    echo "Waiting for VNC server to initialize (xdpyinfo not available)..."
    sleep 5
fi

# Start websockify in background to serve the VNC connection via web
websockify -D \
    --web=/usr/share/novnc/ \
    --cert=~/novnc.pem 80 localhost:5901

# Wait a bit more for websockify to start
sleep 2

# alter the below script to invoke different applications
/startapp.sh

tail -f /dev/null
