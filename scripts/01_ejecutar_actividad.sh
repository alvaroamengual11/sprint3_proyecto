#!/bin/bash
# ==============================================================================
# Script para la Actividad con 2 ROBOTS (robot_1 y robot_2) con sus ruedas
# ==============================================================================

source /opt/ros/humble/setup.bash

# Cerrar publicadores anteriores que hayan quedado colgados
killall -q -9 static_transform_publisher 2>/dev/null
sleep 0.5

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_RVIZ="$SCRIPT_DIR/../config/rviz_actividad.rviz"

echo "=========================================================="
echo " Publicando transformaciones para LOS DOS ROBOTS:"
echo "  - world   -> robot_1"
echo "  - robot_1 -> robot_2"
echo "  - Ruedas de robot_1: l_wheel_1 y r_wheel_1"
echo "  - Ruedas de robot_2: l_wheel_2 y r_wheel_2"
echo "=========================================================="

# 1. world -> robot_1 (x=2, y=1, z=0, yaw=0.785 rad [45°])
ros2 run tf2_ros static_transform_publisher 2 1 0 0.785 0 0 world robot_1 &
PID1=$!

# 2. robot_1 -> robot_2 (x=1, y=0, z=0)
ros2 run tf2_ros static_transform_publisher 1 0 0 0 0 0 robot_1 robot_2 &
PID2=$!

# 3. Ruedas de robot_1 (+0.5m y -0.5m en el eje Y)
ros2 run tf2_ros static_transform_publisher 0 0.5 0 0 0 0 robot_1 l_wheel_1 &
PID3=$!
ros2 run tf2_ros static_transform_publisher 0 -0.5 0 0 0 0 robot_1 r_wheel_1 &
PID4=$!

# 4. Ruedas de robot_2 (+0.5m y -0.5m en el eje Y)
ros2 run tf2_ros static_transform_publisher 0 0.5 0 0 0 0 robot_2 l_wheel_2 &
PID5=$!
ros2 run tf2_ros static_transform_publisher 0 -0.5 0 0 0 0 robot_2 r_wheel_2 &
PID6=$!

cleanup() {
    echo ""
    echo "Cerrando publicaciones de TF..."
    kill -9 $PID1 $PID2 $PID3 $PID4 $PID5 $PID6 2>/dev/null
    killall -q -9 static_transform_publisher 2>/dev/null
    echo "Listo."
}
trap cleanup EXIT INT TERM

echo "Abriendo RViz2..."
rviz2 -d "$CONFIG_RVIZ"
