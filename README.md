# PX4-AirSim-QGC Drone Swarm Simulation

Complete automated setup for **multi-drone swarm simulation** using PX4 SITL, AirSim, and QGroundControl.

![PX4](https://img.shields.io/badge/PX4-SITL-blue)
![AirSim](https://img.shields.io/badge/AirSim-1.8.1-orange)
![QGC](https://img.shields.io/badge/QGroundControl-Latest-green)
![Ubuntu](https://img.shields.io/badge/Ubuntu-22.04-purple)

## 🚀 Quick Start

### One-Time Setup
```bash
git clone -b swarm https://github.com/Asad1914/PX4-AirSim-QGC.git
cd PX4-AirSim-QGC
chmod +x *.sh
./setup_complete.sh
```

### Running a Drone Swarm
```bash
# Step 1: Start swarm (specify number of drones 1-10)
./start_swarm.sh 3

# Step 2: Start AirSim (after PX4 shows "Waiting for simulator")
./start_airsim.sh

# Step 3: Start QGroundControl (after AirSim window opens)
./start_qgc.sh

# To stop everything
./stop_swarm.sh
```

---

## 📁 Files Overview

| Script | Description |
|--------|-------------|
| `setup_complete.sh` | **One-time setup** - installs PX4, AirSim, QGC |
| `start_swarm.sh <N>` | Start N-drone swarm (1-10 drones) |
| `stop_swarm.sh` | Stop all running drones |
| `generate_swarm_settings.sh <N>` | Generate AirSim config for N drones |
| `start_airsim.sh` | Launch AirSim simulator |
| `start_qgc.sh` | Launch QGroundControl |

---

## 🛠️ How It Works

### Architecture
```
┌──────────────────────────────────────────────────────────────┐
│                        AirSim Simulator                       │
│                    (Unreal Engine - Blocks)                   │
└───────────────────────────┬──────────────────────────────────┘
                            │ TCP 4560, 4561, 4562...
                            │
┌───────────────────────────┼──────────────────────────────────┐
│                    PX4 SITL Instances                         │
│  ┌─────────┐  ┌─────────┐  ┌─────────┐                       │
│  │ Drone 1 │  │ Drone 2 │  │ Drone 3 │  ...                  │
│  │TCP:4560 │  │TCP:4561 │  │TCP:4562 │                       │
│  │SysID: 1 │  │SysID: 2 │  │SysID: 3 │                       │
│  └────┬────┘  └────┬────┘  └────┬────┘                       │
│       │            │            │                             │
│       └────────────┴────────────┘                             │
│                    │ UDP 14550 (MAVLink)                      │
└────────────────────┼─────────────────────────────────────────┘
                     │
┌────────────────────▼─────────────────────────────────────────┐
│                   QGroundControl                              │
│            (Ground Control Station)                           │
│         Shows all drones on map view                          │
└──────────────────────────────────────────────────────────────┘
```

### Port Mapping (per drone)
| Drone | TCP Port | MAVLink Local | MAVLink Remote | System ID |
|-------|----------|---------------|----------------|-----------|
| 1 | 4560 | 14540 | 14580 | 1 |
| 2 | 4561 | 14541 | 14581 | 2 |
| 3 | 4562 | 14542 | 14582 | 3 |
| N | 4560+N | 14540+N | 14580+N | N |

---

## 📋 Prerequisites

- **Ubuntu 20.04 / 22.04 LTS**
- **GPU** with OpenGL support
- **16GB+ RAM** recommended for swarms
- **~3GB disk space**

---

## ⚠️ Troubleshooting

### AirSim crashes with "Exception occurred while updating world"
- Make sure PX4 is running BEFORE starting AirSim
- Check PX4 log: `tail -f ~/PX4/PX4-Autopilot/build/px4_sitl_default/instance_0/out.log`
- It should show "Waiting for simulator on TCP port 4560"

### QGC shows "Disconnected"
- AirSim must be running and connected to PX4
- Check if PX4 log shows "Simulator connected on TCP port 4560"
- Zoom out on QGC map (scroll wheel) to see drones

### PX4 shows "poll timeout"
- AirSim is not connected or crashed
- Restart: `./stop_swarm.sh` then `./start_swarm.sh 3`

### Map tiles not loading in QGC
- This is normal - just Bing Maps caching issues
- Zoom out to see lower-resolution tiles

---

## 📚 References

- [PX4 Multi-Vehicle SITL](https://microsoft.github.io/AirSim/px4_multi_vehicle/)
- [AirSim PX4 Setup](https://microsoft.github.io/AirSim/px4_sitl/)
- [QGroundControl Docs](https://docs.qgroundcontrol.com/)

---

## 📄 License

MIT License
