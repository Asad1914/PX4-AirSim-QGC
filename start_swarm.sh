#!/bin/bash
#===============================================================================
# Start PX4 SITL Swarm - Launches multiple PX4 instances for AirSim
# Usage: ./start_swarm.sh <num_drones>
#===============================================================================

set -e

NUM_DRONES=${1:-3}
PX4_DIR="$HOME/PX4/PX4-Autopilot"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_PATH="$PX4_DIR/build/px4_sitl_default"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

if [ "$NUM_DRONES" -lt 1 ] || [ "$NUM_DRONES" -gt 10 ]; then
    echo -e "${RED}Usage: $0 <num_drones> (1-10)${NC}"
    exit 1
fi

if [ ! -d "$PX4_DIR" ]; then
    echo -e "${RED}Error: PX4-Autopilot not found at $PX4_DIR${NC}"
    exit 1
fi

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║           PX4 Drone Swarm - $NUM_DRONES Drones                         ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"

# Step 1: Generate AirSim settings
echo -e "${YELLOW}[1/4] Generating AirSim settings for $NUM_DRONES drones...${NC}"
"$SCRIPT_DIR/generate_swarm_settings.sh" "$NUM_DRONES"

# Step 2: Build PX4 if needed
echo -e "${YELLOW}[2/4] Checking PX4 build...${NC}"
export PATH="/usr/bin:$PATH"
cd "$PX4_DIR"
if [ ! -f "$BUILD_PATH/bin/px4" ]; then
    echo -e "${GREEN}  → Building PX4 SITL (first time only)...${NC}"
    make px4_sitl_default > /dev/null 2>&1
fi

# Step 3: Kill any existing PX4 instances
echo -e "${YELLOW}[3/4] Stopping existing PX4 instances...${NC}"
pkill -x px4 2>/dev/null || true
sleep 2

# Step 4: Start PX4 instances
echo -e "${YELLOW}[4/4] Starting $NUM_DRONES PX4 SITL instances...${NC}"

# Set the simulation model for AirSim (none = external simulator)
export PX4_SIM_MODEL=none_iris

for ((i=0; i<NUM_DRONES; i++)); do
    TCP_PORT=$((4560 + i))
    
    # Create instance directory
    INSTANCE_DIR="$BUILD_PATH/instance_$i"
    mkdir -p "$INSTANCE_DIR"
    
    echo -e "${GREEN}  → Starting Drone$((i+1)) (instance $i, TCP port $TCP_PORT)...${NC}"
    
    # Start PX4 instance in background
    pushd "$INSTANCE_DIR" &>/dev/null
    $BUILD_PATH/bin/px4 -i $i -d "$BUILD_PATH/etc" > out.log 2> err.log &
    popd &>/dev/null
    
    sleep 2
done

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║              Swarm Started Successfully!                     ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${BLUE}PX4 Instances:${NC}"
for ((i=0; i<NUM_DRONES; i++)); do
    echo "  Drone$((i+1)): TCP=$((4560+i)), Log: $BUILD_PATH/instance_$i/out.log"
done
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "  1. Check logs for 'Waiting for simulator on TCP port'"
echo "     tail -f $BUILD_PATH/instance_0/out.log"
echo "  2. Run: ./start_airsim.sh"
echo "  3. Run: ./start_qgc.sh"
echo ""
echo -e "${BLUE}To stop the swarm:${NC} ./stop_swarm.sh"
echo ""
