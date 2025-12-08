#!/bin/bash
#===============================================================================
# Stop all PX4 Swarm instances
#===============================================================================

echo "Stopping PX4 swarm..."

# Kill tmux session
tmux kill-session -t px4swarm 2>/dev/null && echo "  → Killed tmux session"

# Kill any remaining PX4 processes
pkill -9 -f "bin/px4" 2>/dev/null && echo "  → Killed PX4 processes"
pkill -9 -f "px4_sitl" 2>/dev/null || true

echo "✓ Swarm stopped"
