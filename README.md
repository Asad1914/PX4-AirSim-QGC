# PX4-AirSim-QGC Drone Simulation Environment

A complete, automated setup for drone simulation using **PX4 SITL**, **AirSim**, and **QGroundControl**.

**Now with Swarm Support!** 🐝

![PX4](https://img.shields.io/badge/PX4-SITL-blue)
![AirSim](https://img.shields.io/badge/AirSim-1.8.1-orange)
![QGC](https://img.shields.io/badge/QGroundControl-Latest-green)
![Ubuntu](https://img.shields.io/badge/Ubuntu-22.04-purple)

## Quick Start

```bash
git clone https://github.com/Asad1914/PX4-AirSim-QGC.git
cd PX4-AirSim-QGC
chmod +x *.sh
./setup_complete.sh
```

## Swarm Mode (Multiple Drones)

Launch a swarm of 1-10 drones:

```bash
# Start 5 drone swarm
./start_swarm.sh 5

# View PX4 consoles in tmux
tmux attach -t px4swarm

# After all drones show "Waiting for simulator"
./start_airsim.sh
./start_qgc.sh

# Stop the swarm
./stop_swarm.sh
```

## Single Drone Mode

```bash
# Terminal 1
./start_px4.sh

# Terminal 2 (after PX4 shows "Waiting for simulator")
./start_airsim.sh

# Terminal 3
./start_qgc.sh
```

## Files

| Script | Purpose |
|--------|---------|
| `setup_complete.sh` | Full automated setup |
| `start_swarm.sh <N>` | **Start N-drone swarm** |
| `stop_swarm.sh` | Stop all drones |
| `generate_swarm_settings.sh <N>` | Generate AirSim config for N drones |
| `start_px4.sh` | Start single PX4 SITL |
| `start_airsim.sh` | Start AirSim simulator |
| `start_qgc.sh` | Start QGroundControl |

## Architecture

### Single Drone
```
PX4 SITL ←→ TCP 4560 ←→ AirSim ←→ Display
     ↓
QGroundControl (UDP 14550)
```

### Swarm (5 drones)
```
PX4 Instance 0 ←→ TCP 4560 ←→ Drone1
PX4 Instance 1 ←→ TCP 4561 ←→ Drone2
PX4 Instance 2 ←→ TCP 4562 ←→ Drone3   ←→ AirSim ←→ Display
PX4 Instance 3 ←→ TCP 4563 ←→ Drone4
PX4 Instance 4 ←→ TCP 4564 ←→ Drone5
         ↓
   QGroundControl (sees all drones)
```

## System Requirements

- Ubuntu 20.04 / 22.04 LTS
- GPU with OpenGL support
- 8GB+ RAM (16GB+ recommended for swarms)
- ~2GB disk space

## Troubleshooting

### Drones not connecting
- Ensure all PX4 instances show "Waiting for simulator"
- Check `~/Documents/AirSim/settings.json` has correct ports

### Stop everything
```bash
./stop_swarm.sh
pkill -f "Blocks.sh"
```

## References

- [PX4 Multi-Vehicle SITL](https://microsoft.github.io/AirSim/px4_multi_vehicle/)
- [PX4 AirSim Documentation](https://docs.px4.io/main/en/sim_airsim/)
- [QGroundControl User Guide](https://docs.qgroundcontrol.com/)

## License

MIT License
