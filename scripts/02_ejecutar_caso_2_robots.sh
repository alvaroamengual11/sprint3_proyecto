#!/bin/bash
# ==============================================================================
# Script para ejecutar la Actividad con 2 robots (robot_1 y robot_2) y sus ruedas
# ==============================================================================

# Cargar ROS 2 Humble
source /opt/ros/humble/setup.bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_RVIZ="$SCRIPT_DIR/../config/rviz_actividad.rviz"

echo "=========================================================="
echo " Iniciando transformaciones para robot_1 y robot_2..."
echo "=========================================================="

# 1. world -> robot_1
ros2 run tf2_ros static_transform_publisher 2 1 0 0.785 0 0 world robot_1 &
PID1=$!

# 2. robot_1 -> robot_2
ros2 run tf2_ros static_transform_publisher 1 0 0 0 0 0 robot_1 robot_2 &
PID2=$!

# 3. Ruedas de robot_1
ros2 run tf2_ros static_transform_publisher 0 0.5 0 0 0 0 robot_1 robot_1_l_wheel &
PID3=$!
ros2 run tf2_ros static_transform_publisher 0 -0.5 0 0 0 0 robot_1 robot_1_r_wheel &
PID4=$!

# 4. Ruedas de robot_2
ros2 run tf2_ros static_transform_publisher 0 0.5 0 0 0 0 robot_2 robot_2_l_wheel &
PID5=$!
ros2 run tf2_ros static_transform_publisher 0 -0.5 0 0 0 0 robot_2 robot_2_r_wheel &
PID6=$!

cleanup() {
    echo ""
    echo "Cerrando publicaciones de TF..."
    kill $PID1 $PID2 $PID3 $PID4 $PID5 $PID6 2>/dev/null
    wait $PID1 $PID2 $PID3 $PID4 $PID5 $PID6 2>/dev/null
    echo "Todo cerrado correctamente."
}
trap cleanup EXIT INT TERM

echo ""
echo "Abriendo RViz2..."
rviz2 -d "$CONFIG_RVIZ"
