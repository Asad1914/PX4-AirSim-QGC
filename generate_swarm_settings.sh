#!/bin/bash
#===============================================================================
# Generate AirSim settings.json for N-drone swarm
# Usage: ./generate_swarm_settings.sh <num_drones>
#===============================================================================

NUM_DRONES=${1:-3}

if [ "$NUM_DRONES" -lt 1 ] || [ "$NUM_DRONES" -gt 10 ]; then
    echo "Usage: $0 <num_drones> (1-10)"
    exit 1
fi

SETTINGS_FILE="$HOME/Documents/AirSim/settings.json"
mkdir -p "$HOME/Documents/AirSim"

echo "Generating settings for $NUM_DRONES drone(s)..."

# Start JSON with OriginGeopoint for GPS coordinates (Seattle area)
cat > "$SETTINGS_FILE" << 'HEADER'
{
    "SettingsVersion": 1.2,
    "SimMode": "Multirotor",
    "ClockType": "SteppableClock",
    "LocalHostIp": "127.0.0.1",
    "OriginGeopoint": {
        "Latitude": 47.641468,
        "Longitude": -122.140165,
        "Altitude": 122.0
    },
    "Vehicles": {
HEADER

# Calculate drone positions in a grid formation
# Spacing: 5 meters apart for better separation
SPACING=5

for ((i=0; i<NUM_DRONES; i++)); do
    # Calculate grid position (2D array layout)
    ROW=$((i / 4))
    COL=$((i % 4))
    X=$((COL * SPACING))
    Y=$((ROW * SPACING))
    
    # Ports: TCP starts at 4560, Control ports at 14540/14580
    TCP_PORT=$((4560 + i))
    CONTROL_LOCAL=$((14540 + i))
    CONTROL_REMOTE=$((14580 + i))
    
    # Each drone needs unique system ID for QGC to distinguish them
    SYS_ID=$((i + 1))
    
    # Generate vehicle entry
    COMMA=""
    if [ $i -lt $((NUM_DRONES - 1)) ]; then
        COMMA=","
    fi
    
    cat >> "$SETTINGS_FILE" << EOF
        "Drone$((i+1))": {
            "VehicleType": "PX4Multirotor",
            "UseSerial": false,
            "LockStep": true,
            "UseTcp": true,
            "TcpPort": $TCP_PORT,
            "ControlPortLocal": $CONTROL_LOCAL,
            "ControlPortRemote": $CONTROL_REMOTE,
            "LocalHostIp": "127.0.0.1",
            "X": $X, "Y": $Y, "Z": 0,
            "Sensors": {
                "Barometer": {
                    "SensorType": 1,
                    "Enabled": true,
                    "PressureFactorSigma": 0.0001825
                },
                "Imu": {
                    "SensorType": 2,
                    "Enabled": true
                },
                "Gps": {
                    "SensorType": 3,
                    "Enabled": true
                },
                "Magnetometer": {
                    "SensorType": 4,
                    "Enabled": true
                }
            },
            "Parameters": {
                "NAV_RCL_ACT": 0,
                "NAV_DLL_ACT": 0,
                "COM_RCL_EXCEPT": 4,
                "MAV_SYS_ID": $SYS_ID
            }
        }$COMMA
EOF
done

# Close JSON
cat >> "$SETTINGS_FILE" << 'FOOTER'
    }
}
FOOTER

echo "✓ Created $SETTINGS_FILE with $NUM_DRONES drone(s)"
echo ""
echo "GPS Origin: 47.641468, -122.140165 (Seattle area)"
echo ""
echo "Drone configuration:"
for ((i=0; i<NUM_DRONES; i++)); do
    ROW=$((i / 4))
    COL=$((i % 4))
    X=$((COL * SPACING))
    Y=$((ROW * SPACING))
    echo "  Drone$((i+1)): SysID=$((i+1)), X=$X, Y=$Y, TCP=$((4560+i))"
done
