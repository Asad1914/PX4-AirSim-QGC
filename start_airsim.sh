#!/bin/bash
# Start AirSim Blocks environment
# Run this AFTER starting PX4 SITL

set -e

AIRSIM_DIR="$HOME/AirSim/Blocks/LinuxBlocks1.8.1/LinuxNoEditor"
AIRSIM_EXECUTABLE="$AIRSIM_DIR/Blocks.sh"

if [ ! -f "$AIRSIM_EXECUTABLE" ]; then
    echo "Error: AirSim not found at $AIRSIM_EXECUTABLE"
    echo "Please run download_airsim.sh first"
    exit 1
fi

echo "========================================"
echo "Starting AirSim"
echo "========================================"
echo ""
echo "Make sure PX4 SITL is running first!"
echo ""

cd "$AIRSIM_DIR"
./Blocks.sh -windowed -ResX=1280 -ResY=720
