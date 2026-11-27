#!/bin/bash
# ==============================================================================
# Script combinado: Lanza Gazebo y Cartographer SLAM juntos
# ==============================================================================

source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=burger
export GAZEBO_MODEL_PATH=$GAZEBO_MODEL_PATH:/opt/ros/humble/share/turtlebot3_gazebo/models

echo "=========================================================="
echo " 1. Arrancando Gazebo (TurtleBot3 World)..."
echo "=========================================================="
ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py &
GAZEBO_PID=$!

echo "Esperando 6 segundos a que Gazebo inicialice..."
sleep 6

echo "=========================================================="
echo " 2. Arrancando SLAM Cartographer y RViz2..."
echo "=========================================================="
ros2 launch turtlebot3_cartographer cartographer.launch.py use_sim_time:=True &
SLAM_PID=$!

cleanup() {
    echo ""
    echo "Deteniendo simulación y SLAM..."
    kill $SLAM_PID $GAZEBO_PID 2>/dev/null
    killall -q -9 gzserver gzclient rviz2 2>/dev/null
    echo "Listo."
}
trap cleanup EXIT INT TERM

wait $SLAM_PID
