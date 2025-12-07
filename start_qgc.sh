#!/bin/bash
# Start QGroundControl
# Can be run at any time - will auto-connect to PX4 SITL

QGC_PATH="$HOME/Applications/QGroundControl.AppImage"

if [ ! -f "$QGC_PATH" ]; then
    echo "Error: QGroundControl not found at $QGC_PATH"
    echo "Please run install_qgc.sh first"
    exit 1
fi

echo "Starting QGroundControl..."
echo "It will auto-connect to PX4 SITL on UDP port 14550"
echo ""

"$QGC_PATH" &
