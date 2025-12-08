#!/bin/bash
#===============================================================================
# Start PX4 SITL Swarm - Launches multiple PX4 instances
# Usage: ./start_swarm.sh <num_drones>
#===============================================================================

set -e

NUM_DRONES=${1:-3}
PX4_DIR="$HOME/PX4/PX4-Autopilot"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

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
echo -e "${YELLOW}[1/3] Generating AirSim settings for $NUM_DRONES drones...${NC}"
"$SCRIPT_DIR/generate_swarm_settings.sh" "$NUM_DRONES"

# Step 2: Kill any existing PX4 instances
echo -e "${YELLOW}[2/3] Stopping existing PX4 instances...${NC}"
pkill -f "px4" 2>/dev/null || true
pkill -f "bin/px4" 2>/dev/null || true
sleep 2

# Step 3: Check if tmux is installed
if ! command -v tmux &> /dev/null; then
    echo -e "${YELLOW}Installing tmux...${NC}"
    sudo apt-get install -y tmux
fi

# Kill existing swarm session
tmux kill-session -t px4swarm 2>/dev/null || true

# Step 4: Start PX4 instances in tmux
echo -e "${YELLOW}[3/3] Starting $NUM_DRONES PX4 SITL instances...${NC}"

# Use system cmake
export PATH="/usr/bin:$PATH"

# Build PX4 first if needed
cd "$PX4_DIR"
if [ ! -f "build/px4_sitl_default/bin/px4" ]; then
    echo -e "${GREEN}  → Building PX4 SITL (first time only)...${NC}"
    make px4_sitl_default > /dev/null 2>&1
fi

# Create new tmux session
tmux new-session -d -s px4swarm -n "info" "echo 'PX4 Swarm Control - $NUM_DRONES drones'; echo ''; echo 'Windows: 0=info, 1-$NUM_DRONES=drones'; echo ''; echo 'Ctrl+B then number to switch'; echo 'Ctrl+B then D to detach'; echo ''; echo 'Run start_airsim.sh after all drones show Waiting for simulator'; read"

# Start each PX4 instance
for ((i=0; i<NUM_DRONES; i++)); do
    INSTANCE=$i
    TCP_PORT=$((4560 + i))
    
    echo -e "${GREEN}  → Starting Drone$((i+1)) (instance $i, TCP port $TCP_PORT)...${NC}"
    
    # Create instance directory
    INSTANCE_DIR="$PX4_DIR/build/px4_sitl_default/instance_$i"
    mkdir -p "$INSTANCE_DIR"
    
    # Start PX4 instance in new tmux window
    tmux new-window -t px4swarm -n "drone$((i+1))" "cd $INSTANCE_DIR && $PX4_DIR/build/px4_sitl_default/bin/px4 -i $i -d $PX4_DIR/build/px4_sitl_default/etc -s etc/init.d-posix/rcS 2>&1; read"
    
    sleep 2
done

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║              Swarm Started Successfully!                     ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${BLUE}Commands:${NC}"
echo "  View PX4 consoles:  tmux attach -t px4swarm"
echo "  Switch windows:     Ctrl+B then 1,2,3..."
echo "  Detach:             Ctrl+B then D"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "  1. Wait for all drones to show 'Waiting for simulator'"
echo "  2. Run: ./start_airsim.sh"
echo "  3. Run: ./start_qgc.sh"
echo ""
