#!/bin/bash
#===============================================================================
# PX4 + AirSim + QGroundControl - Complete Automated Setup
# This script sets up the entire drone simulation environment automatically
#===============================================================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Directories
PX4_DIR="$HOME/PX4"
AIRSIM_DIR="$HOME/AirSim"
QGC_DIR="$HOME/Applications"
AIRSIM_SETTINGS_DIR="$HOME/Documents/AirSim"

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║     PX4 + AirSim + QGroundControl Automated Setup            ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

#-------------------------------------------------------------------------------
# Step 1: Install PX4 Dependencies
#-------------------------------------------------------------------------------
install_px4_deps() {
    echo -e "${YELLOW}[1/6] Installing PX4 dependencies...${NC}"
    
    if [ -d "$PX4_DIR/PX4-Autopilot" ]; then
        echo -e "${GREEN}  → PX4-Autopilot already exists, updating...${NC}"
        cd "$PX4_DIR/PX4-Autopilot"
        git pull || true
    else
        echo -e "${GREEN}  → Cloning PX4-Autopilot...${NC}"
        mkdir -p "$PX4_DIR"
        cd "$PX4_DIR"
        git clone https://github.com/PX4/PX4-Autopilot.git --recursive --depth 1
    fi
    
    cd "$PX4_DIR/PX4-Autopilot"
    echo -e "${GREEN}  → Running PX4 dependency installer...${NC}"
    bash ./Tools/setup/ubuntu.sh --no-nuttx --no-sim-tools
    
    echo -e "${GREEN}  ✓ PX4 dependencies installed${NC}"
}

#-------------------------------------------------------------------------------
# Step 2: Build PX4 SITL
#-------------------------------------------------------------------------------
build_px4() {
    echo -e "${YELLOW}[2/6] Building PX4 SITL...${NC}"
    
    cd "$PX4_DIR/PX4-Autopilot"
    
    # Use system cmake to avoid version conflicts
    export PATH="/usr/bin:$PATH"
    
    # Clean build if needed
    if [ -d "build/px4_sitl_default" ]; then
        echo -e "${GREEN}  → PX4 already built, skipping rebuild${NC}"
    else
        echo -e "${GREEN}  → Building PX4 (this takes 5-10 minutes)...${NC}"
        make px4_sitl_default
    fi
    
    echo -e "${GREEN}  ✓ PX4 SITL ready${NC}"
}

#-------------------------------------------------------------------------------
# Step 3: Download AirSim
#-------------------------------------------------------------------------------
download_airsim() {
    echo -e "${YELLOW}[3/6] Downloading AirSim...${NC}"
    
    mkdir -p "$AIRSIM_DIR"
    cd "$AIRSIM_DIR"
    
    if [ -d "Blocks" ]; then
        echo -e "${GREEN}  → AirSim already downloaded${NC}"
    else
        echo -e "${GREEN}  → Downloading AirSim Blocks environment (~136MB)...${NC}"
        wget -q --show-progress "https://github.com/microsoft/AirSim/releases/download/v1.8.1/Blocks.zip" -O Blocks.zip
        echo -e "${GREEN}  → Extracting...${NC}"
        unzip -q Blocks.zip -d Blocks
        rm Blocks.zip
    fi
    
    # Make executable
    chmod +x "$AIRSIM_DIR/Blocks/LinuxBlocks1.8.1/LinuxNoEditor/Blocks.sh" 2>/dev/null || true
    
    echo -e "${GREEN}  ✓ AirSim ready${NC}"
}

#-------------------------------------------------------------------------------
# Step 4: Configure AirSim settings.json
#-------------------------------------------------------------------------------
configure_airsim() {
    echo -e "${YELLOW}[4/6] Configuring AirSim for PX4...${NC}"
    
    mkdir -p "$AIRSIM_SETTINGS_DIR"
    
    cat > "$AIRSIM_SETTINGS_DIR/settings.json" << 'EOF'
{
    "SettingsVersion": 1.2,
    "SimMode": "Multirotor",
    "ClockType": "SteppableClock",
    "Vehicles": {
        "PX4": {
            "VehicleType": "PX4Multirotor",
            "UseSerial": false,
            "LockStep": true,
            "UseTcp": true,
            "TcpPort": 4560,
            "ControlPortLocal": 14540,
            "ControlPortRemote": 14580,
            "Sensors": {
                "Barometer": {
                    "SensorType": 1,
                    "Enabled": true,
                    "PressureFactorSigma": 0.0001825
                }
            },
            "Parameters": {
                "NAV_RCL_ACT": 0,
                "NAV_DLL_ACT": 0,
                "COM_RCL_EXCEPT": 4
            }
        }
    }
}
EOF
    
    echo -e "${GREEN}  ✓ AirSim configured${NC}"
}

#-------------------------------------------------------------------------------
# Step 5: Download QGroundControl
#-------------------------------------------------------------------------------
download_qgc() {
    echo -e "${YELLOW}[5/6] Installing QGroundControl...${NC}"
    
    mkdir -p "$QGC_DIR"
    cd "$QGC_DIR"
    
    if [ -f "QGroundControl.AppImage" ]; then
        echo -e "${GREEN}  → QGroundControl already installed${NC}"
    else
        echo -e "${GREEN}  → Downloading QGroundControl (~172MB)...${NC}"
        wget -q --show-progress "https://d176tv9ibo4jno.cloudfront.net/latest/QGroundControl-x86_64.AppImage" -O QGroundControl.AppImage
        chmod +x QGroundControl.AppImage
    fi
    
    # Install GStreamer dependencies
    echo -e "${GREEN}  → Installing video dependencies...${NC}"
    sudo apt-get install -y -qq gstreamer1.0-plugins-bad gstreamer1.0-libav gstreamer1.0-gl libfuse2 2>/dev/null || true
    
    echo -e "${GREEN}  ✓ QGroundControl ready${NC}"
}

#-------------------------------------------------------------------------------
# Step 6: Create launcher scripts
#-------------------------------------------------------------------------------
create_launchers() {
    echo -e "${YELLOW}[6/6] Creating launcher scripts...${NC}"
    
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    
    # Start PX4 script
    cat > "$SCRIPT_DIR/start_px4.sh" << 'EOF'
#!/bin/bash
# Start PX4 SITL - Run this FIRST
cd ~/PX4/PX4-Autopilot
export PATH="/usr/bin:$PATH"
pkill -f "bin/px4" 2>/dev/null || true
sleep 1
echo "Starting PX4 SITL..."
make px4_sitl_default none_iris
EOF
    chmod +x "$SCRIPT_DIR/start_px4.sh"
    
    # Start AirSim script
    cat > "$SCRIPT_DIR/start_airsim.sh" << 'EOF'
#!/bin/bash
# Start AirSim - Run AFTER PX4 shows "Waiting for simulator"
AIRSIM_PATH="$HOME/AirSim/Blocks/LinuxBlocks1.8.1/LinuxNoEditor/Blocks.sh"
if [ -f "$AIRSIM_PATH" ]; then
    echo "Starting AirSim..."
    "$AIRSIM_PATH" -windowed -ResX=1280 -ResY=720
else
    echo "Error: AirSim not found at $AIRSIM_PATH"
fi
EOF
    chmod +x "$SCRIPT_DIR/start_airsim.sh"
    
    # Start QGC script
    cat > "$SCRIPT_DIR/start_qgc.sh" << 'EOF'
#!/bin/bash
# Start QGroundControl
QGC_PATH="$HOME/Applications/QGroundControl.AppImage"
if [ -f "$QGC_PATH" ]; then
    echo "Starting QGroundControl..."
    "$QGC_PATH" &
else
    echo "Error: QGroundControl not found at $QGC_PATH"
fi
EOF
    chmod +x "$SCRIPT_DIR/start_qgc.sh"
    
    # Run All script (uses tmux)
    cat > "$SCRIPT_DIR/run_simulation.sh" << 'EOF'
#!/bin/bash
# Run complete simulation in tmux
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Check if tmux is installed
if ! command -v tmux &> /dev/null; then
    echo "Installing tmux..."
    sudo apt-get install -y tmux
fi

# Kill any existing session
tmux kill-session -t px4sim 2>/dev/null || true

# Create new tmux session with PX4
tmux new-session -d -s px4sim -n px4 "cd ~/PX4/PX4-Autopilot && export PATH='/usr/bin:\$PATH' && pkill -f 'bin/px4' 2>/dev/null; sleep 1; make px4_sitl_default none_iris"

# Wait for PX4 to start
echo "Waiting for PX4 to initialize..."
sleep 10

# Start AirSim in new window
tmux new-window -t px4sim -n airsim "$SCRIPT_DIR/start_airsim.sh"

# Wait for AirSim
sleep 5

# Start QGC in new window
tmux new-window -t px4sim -n qgc "$SCRIPT_DIR/start_qgc.sh"

echo ""
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  Simulation started in tmux session 'px4sim'                 ║"
echo "║  Run: tmux attach -t px4sim   to view                        ║"
echo "║  Use Ctrl+B then number (0,1,2) to switch windows            ║"
echo "║  Use Ctrl+B then D to detach                                 ║"
echo "╚══════════════════════════════════════════════════════════════╝"
EOF
    chmod +x "$SCRIPT_DIR/run_simulation.sh"
    
    echo -e "${GREEN}  ✓ Launcher scripts created${NC}"
}

#-------------------------------------------------------------------------------
# Main
#-------------------------------------------------------------------------------
main() {
    # Check if running as root
    if [ "$EUID" -eq 0 ]; then
        echo -e "${RED}Please do not run as root. The script will ask for sudo when needed.${NC}"
        exit 1
    fi
    
    echo "This will install:"
    echo "  • PX4-Autopilot (SITL firmware)"
    echo "  • AirSim (Blocks environment)"
    echo "  • QGroundControl"
    echo ""
    read -p "Press Enter to continue or Ctrl+C to cancel..."
    echo ""
    
    install_px4_deps
    build_px4
    download_airsim
    configure_airsim
    download_qgc
    create_launchers
    
    echo ""
    echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║                    Setup Complete! ✓                         ║${NC}"
    echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${GREEN}To run the simulation:${NC}"
    echo ""
    echo "  Option 1 - All in one (uses tmux):"
    echo "    ./run_simulation.sh"
    echo ""
    echo "  Option 2 - Manual (3 terminals):"
    echo "    Terminal 1: ./start_px4.sh"
    echo "    Terminal 2: ./start_airsim.sh  (after PX4 shows 'Waiting for simulator')"
    echo "    Terminal 3: ./start_qgc.sh"
    echo ""
}

main "$@"
