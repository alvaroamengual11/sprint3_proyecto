#!/bin/bash
# ==============================================================================
# Script para la Actividad con 1 SOLO ROBOT (robot_base con l_wheel y r_wheel)
# ==============================================================================

source /opt/ros/humble/setup.bash

killall -q -9 static_transform_publisher 2>/dev/null
sleep 0.5

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_RVIZ="$SCRIPT_DIR/../config/rviz_actividad.rviz"

ros2 run tf2_ros static_transform_publisher 2 0.3 0 0 0 0 world robot_base &
PID1=$!
ros2 run tf2_ros static_transform_publisher 0 0.8 0 0 0 0 robot_base l_wheel &
PID2=$!
ros2 run tf2_ros static_transform_publisher 0 -0.8 0 0 0 0 robot_base r_wheel &
PID3=$!

cleanup() {
    kill -9 $PID1 $PID2 $PID3 2>/dev/null
    killall -q -9 static_transform_publisher 2>/dev/null
}
trap cleanup EXIT INT TERM

rviz2 -d "$CONFIG_RVIZ"
