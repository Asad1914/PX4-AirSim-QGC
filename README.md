# PX4-AirSim-QGC Drone Simulation Environment

A complete, automated setup for drone simulation using **PX4 SITL**, **AirSim**, and **QGroundControl** on Ubuntu Linux.

![PX4](https://img.shields.io/badge/PX4-SITL-blue)
![AirSim](https://img.shields.io/badge/AirSim-1.8.1-orange)
![QGC](https://img.shields.io/badge/QGroundControl-Latest-green)
![Ubuntu](https://img.shields.io/badge/Ubuntu-22.04-purple)

## Quick Start

```bash
# Clone and run
git clone https://github.com/YOUR_USERNAME/PX4-AirSim-QGC.git
cd PX4-AirSim-QGC
chmod +x setup_complete.sh
./setup_complete.sh
```

## What Gets Installed

| Component | Description | Size |
|-----------|-------------|------|
| PX4-Autopilot | Flight controller firmware (SITL) | ~500MB |
| AirSim | Unreal Engine drone simulator | ~136MB |
| QGroundControl | Ground control station | ~172MB |

## Running the Simulation

### Option 1: All-in-One (Recommended)
```bash
./run_simulation.sh
```
This uses tmux to run all components. Use `tmux attach -t px4sim` to view.

### Option 2: Manual (3 Terminals)
```bash
# Terminal 1 - Start PX4 first
./start_px4.sh

# Terminal 2 - After PX4 shows "Waiting for simulator"
./start_airsim.sh

# Terminal 3 - Start ground control
./start_qgc.sh
```

## Architecture

```
┌─────────────────┐     TCP 4560      ┌─────────────────┐
│   PX4 SITL      │ ←───────────────→ │    AirSim       │
│  (Autopilot)    │                   │  (Simulator)    │
└────────┬────────┘                   └─────────────────┘
         │
         │ UDP 14550 (MAVLink)
         ↓
┌─────────────────┐
│ QGroundControl  │
│  (Ground GCS)   │
└─────────────────┘
```

## System Requirements

- Ubuntu 20.04 / 22.04 LTS
- GPU with OpenGL support
- 8GB+ RAM recommended
- ~2GB disk space

## Files

| File | Purpose |
|------|---------|
| `setup_complete.sh` | Full automated setup |
| `start_px4.sh` | Start PX4 SITL |
| `start_airsim.sh` | Start AirSim simulator |
| `start_qgc.sh` | Start QGroundControl |
| `run_simulation.sh` | Run all in tmux |

## Troubleshooting

### PX4 already running
```bash
pkill -f "bin/px4"
```

### AirSim crashes
Check `~/Documents/AirSim/settings.json` exists and has correct parameters.

### QGroundControl not connecting
Ensure PX4 SITL is running and showing MAVLink messages.

## References

- [PX4 AirSim Documentation](https://docs.px4.io/main/en/sim_airsim/)
- [AirSim PX4 SITL](https://microsoft.github.io/AirSim/px4_sitl/)
- [QGroundControl User Guide](https://docs.qgroundcontrol.com/)

## License

MIT License
