#!/bin/bash
# Start PX4 SITL for AirSim
# Run this FIRST, before starting AirSim

set -e

PX4_DIR="$HOME/PX4/PX4-Autopilot"

if [ ! -d "$PX4_DIR" ]; then
    echo "Error: PX4-Autopilot not found at $PX4_DIR"
    echo "Please run setup_px4.sh first"
    exit 1
fi

cd "$PX4_DIR"

echo "========================================"
echo "Starting PX4 SITL"
echo "========================================"
echo ""
echo "Waiting for AirSim to connect on TCP port 4560..."
echo "Start AirSim after PX4 console shows 'Waiting for simulator'"
echo ""
echo "Press Ctrl+C to stop"
echo ""

# Use system cmake to avoid version conflicts with pip cmake 4.0
export PATH="/usr/bin:$PATH"

# Build and start PX4 SITL with no simulator attached (AirSim will connect)
make px4_sitl_default none_iris
